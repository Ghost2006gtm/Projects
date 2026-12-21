#include <iostream>
#include <fstream>
#include <string>
#include <vector>
#include <unordered_map>
#include <utility> // for std::move
#include <cctype> // for 
#include <algorithm> // for std::transform
#include <iomanip> // for std::fixed and std::setprecision
using namespace std;

struct Occurrence{
    int wordPos;
    int lineNum;
//zero based indexing
} ;

struct Document{
    string filename;
    int totalWords=0;
    vector<string> lines;
} ;

bool isBlankingline(const string& line){
    for (char c : line){
        if (!std::isspace(static_cast<unsigned char>(c))){
            return false; // Found a non-whitespace character
        }
    }
    return true; // All characters are whitespace
}

void collapseConsecutiveDuplicates(vector<string>& tokens){
    auto new_end = std::unique(tokens.begin(), tokens.end());
    tokens.erase(new_end, tokens.end());
}

// Splits a line into lowercase alphanumeric word tokens by scanning character by character.
// Uses 'current' to build the active word and stores finished words in 'tokens'.
vector<string> tokenizeline(const string& line){
    vector<string> tokens;
    string current;
    for(char c: line){
        // static_cast converts 'c' from a potentially negative signed char (-128..127)
        // into an unsigned char (0..255) so <cctype> functions don't trigger runtime
        // undefined behavior (it still compiles without this cast, but can misbehave or crash).
        unsigned char uc = static_cast<unsigned char>(c);
        // Check whether 'uc' is a valid alphanumeric character (A-Z, a-z, or 0-9).
        if(std::isalnum(uc)){
            // std::tolower returns an int, so static_cast<char> converts it back to a char
            // before appending it to the 'current' character sequence.
            current+=static_cast<char>(std::tolower(uc));
        }
        else{
            if(!current.empty()){ // if it is found that we have reached an unwanted character like blank space or punctuation, we push the current word into the tokens vector and clear it for the next word
                tokens.push_back(std::move(current)); // Move 'current' into 'tokens' to avoid copying
                current.clear(); // Clear 'current' for the next word{

            }
        }
    }
    if(!current.empty()){ // After the loop, check if there's a remaining word to add
        tokens.push_back(std::move(current)); // Move the last word into 'tokens'
    }
    return tokens; // Return the vector of tokens (words) found in the line
}
// Stores the search summary for one matching document.
struct SearchResult {
    int docId;              // Index of this document in 'docs'
    int matchCount;         // Total number of times the exact phrase matched in this file
    vector<int> matchedLines; // Unique, sorted 0-based line numbers where matches occurred
    double tfscore=0.0; //set to 0.0 by default, will be calculated later based on matchCount and totalWords in the document
};

// Checks whether 'word' appears in 'docId' at the exact word position 'targetPos'.
// Returns the 0-based line number if found, or -1 if it does not.
int findWordAtPos(
    const unordered_map<string, unordered_map<int, vector<Occurrence>>>& invertedIndex,
    const string& word,
    int docId,
    int targetPos
) {
    // Use .find() instead of [] because invertedIndex is const (and [] would insert missing keys)
    auto wordIt = invertedIndex.find(word);
    if (wordIt == invertedIndex.end()) {
        return -1; // Word doesn't exist in any document
    }

    // wordIt->second is the inner map: docId -> list of Occurrences
    auto docIt = wordIt->second.find(docId);
    if (docIt == wordIt->second.end()) {
        return -1; // Word doesn't exist in this specific document
    }

    // docIt->second is the vector<Occurrence> for this word in this document
    for (const auto& occ : docIt->second) {
        if (occ.wordPos == targetPos) {
            return occ.lineNum; // Found at the exact position; return its line number
        }
    }

    return -1; // Word is in this document, just not at targetPos
}

// Searches for an exact multi-word (or single-word) phrase across all indexed documents.
// Consecutive tokens in 'tokens' must appear at consecutive wordPos values (p, p+1, p+2, ...).
vector<SearchResult> searchPhrase(
    const unordered_map<string, unordered_map<int, vector<Occurrence>>>& invertedIndex,
    const vector<string>& tokens
) {
    vector<SearchResult> results;
    if (tokens.empty()) {
        return results; // Empty query returns no matches
    }

    // 1. Look up the first query word; if it isn't in the index, the whole phrase cannot match anywhere.
    auto firstWordIt = invertedIndex.find(tokens[0]);
    if (firstWordIt == invertedIndex.end()) {
        return results;
    }

    // 2. Only check documents that actually contain the first query word.
    for (const auto& entry : firstWordIt->second) {
        int docId = entry.first;                            // Document ID
        const vector<Occurrence>& firstWordList = entry.second; // All places tokens[0] appeared here

        int matchCount = 0;
        vector<int> matchedLines;

        // 3. Try starting the phrase at every occurrence of the first word in this document.
        for (const auto& startOcc : firstWordList) {
            // tempLines collects the line number of each word in the phrase (so wrapped
            // phrases across a newline record both lines).
            vector<int> tempLines = { startOcc.lineNum };
            bool matched = true;

            // Check that tokens[1], tokens[2], ... appear right after startOcc at wordPos + 1, + 2, ...
            for (int i = 1; i < static_cast<int>(tokens.size()); ++i) {
                int targetPos = startOcc.wordPos + i;
                int line = findWordAtPos(invertedIndex, tokens[i], docId, targetPos);

                if (line == -1) {
                    // Either the word wasn't next, or a blank-line gap blocked the match
                    matched = false;
                    break;
                }
                tempLines.push_back(line);
            }

            // Only count the match and save its line numbers if every word in the phrase matched.
            if (matched) {
                matchCount++;
                for (int line : tempLines) {
                    matchedLines.push_back(line);
                }
            }
        }

        // 4. Deduplicate line numbers (same-line words/multiple matches on one line only print once),
        //    while keeping matchCount as the true total for ranking.
        if (matchCount > 0) {
            std::sort(matchedLines.begin(), matchedLines.end());
            matchedLines.erase(
                std::unique(matchedLines.begin(), matchedLines.end()),
                matchedLines.end()
            );
            results.push_back({ docId, matchCount, matchedLines });
        }
    }

    return results;
}



// Escapes a string for safe inclusion inside a JSON string literal.
string escapeJson(const string& s) {
    string out;
    out.reserve(s.size());
    for (unsigned char c : s) {
        switch (c) {
            case '"':  out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\b': out += "\\b";  break;
            case '\f': out += "\\f";  break;
            case '\n': out += "\\n";  break;
            case '\r': out += "\\r";  break;
            case '\t': out += "\\t";  break;
            default:
                if (c < 0x20) {
                    char buf[7];
                    snprintf(buf, sizeof(buf), "\\u%04x", c);
                    out += buf;
                } else {
                    out += static_cast<char>(c);
                }
        }
    }
    return out;
}

// Runs a query against the index, computes TF scores, and sorts results:
// tfscore desc -> matchCount desc -> filename asc.
vector<SearchResult> runQuery(
    const unordered_map<string, unordered_map<int, vector<Occurrence>>>& invertedIndex,
    const vector<Document>& docs,
    const vector<string>& tokens
) {
    vector<SearchResult> results = searchPhrase(invertedIndex, tokens);
    for (auto& r : results) {
        if (docs[r.docId].totalWords > 0) {
            r.tfscore = static_cast<double>(r.matchCount) / docs[r.docId].totalWords;
        }
    }
    std::sort(results.begin(), results.end(), [&docs](const SearchResult& a, const SearchResult& b) {
        if (a.tfscore != b.tfscore) {
            return a.tfscore > b.tfscore;
        }
        if (a.matchCount != b.matchCount) {
            return a.matchCount > b.matchCount;
        }
        return docs[a.docId].filename < docs[b.docId].filename;
    });
    return results;
}

int main(int argc, char* argv[]){
    bool jsonMode = (argc >= 2 && string(argv[1]) == "--json");
    string cliQuery;
    if (jsonMode) {
        for (int i = 2; i < argc; ++i) {
            if (i > 2) cliQuery += ' ';
            cliQuery += argv[i];
        }
    }
    vector<string> files = {
        "docs/algorithms_long.md",
        "docs/empty.txt",
        "docs/graphs.md",
        "docs/quantum_intro.md",
        "docs/quick_ref.txt",
        "docs/sorting.md",
        "docs/stl_notes.txt"
    };

    vector<Document> docs;
    unordered_map<string,unordered_map<int,vector<Occurrence>>> invertedIndex;

    // Loop through each file path by reference (avoids copying the path string)
    for(auto &file : files){
        // Open the file for reading (automatically closed when 'in' goes out of scope)
        std::ifstream in(file);
        if(!in.is_open()){
            // Skip files that cannot be opened (missing, wrong path, or no permissions)
            std::cerr << "Warning: could not open " << file << '\n';
            continue;
        }

        // Create a Document record for this file and store its relative path
        Document doc;
        doc.filename = file;

        // Read the file line by line until EOF (strips trailing '\n', keeps blank lines as "")
        string line;
        while (getline(in, line)) {
            doc.lines.push_back(line);
        }

        // Transfer ownership of doc's strings/vector into docs instead of deep-copying
        docs.push_back(std::move(doc));
    }

    // sanity check: print the number of documents read (interactive mode only)
    if (!jsonMode) {
        int docid = 0;
        for (const auto &doc : docs) {
            cout << "Read " << doc.lines.size() << " lines from " << doc.filename
            << " with document ID " << docid++ << '\n';
        }
    }

    // Build the inverted index: maps each word -> document ID -> list of {wordPos, lineNum}
    for(int docid=0;docid<static_cast<int>(docs.size());docid++){
        Document& doc=docs[docid]; // Reference to the current document (no copy, allows updating totalWords)
        int wordPos=0;             // Running 0-based word position within this document

        for(int lineNum=0;lineNum<static_cast<int>(doc.lines.size());lineNum++){
            if(isBlankingline(doc.lines[lineNum])){
                // Blank/whitespace-only line marks a paragraph break: bump wordPos by 1
                // so the last word of one paragraph and first word of the next aren't adjacent
                wordPos++;
                continue;
            }
            else{
                // Split this line into lowercase alphanumeric word tokens
                vector<string>tokens=tokenizeline(doc.lines[lineNum]);
                for(const auto& token:tokens){
                    // [token] finds/creates the word's map, [docid] finds/creates this file's list,
                    // and push_back({wordPos, lineNum}) appends a new Occurrence struct to it
                    invertedIndex[token][docid].push_back({wordPos,lineNum});
                    wordPos++;        // Advance position for the next word
                    doc.totalWords++; // Count real words only (used later for TF scoring)
                }
            }
        }
    }
    if (jsonMode) {
        vector<string> tokens = tokenizeline(cliQuery);
        collapseConsecutiveDuplicates(tokens);
        vector<SearchResult> results = runQuery(invertedIndex, docs, tokens);

        cout << "{\n"
             << "  \"query\": \"" << escapeJson(cliQuery) << "\",\n"
             << "  \"tokens\": [";
        for (size_t i = 0; i < tokens.size(); ++i) {
            if (i > 0) cout << ", ";
            cout << "\"" << escapeJson(tokens[i]) << "\"";
        }
        cout << "],\n"
             << "  \"totalDocs\": " << docs.size() << ",\n"
             << "  \"results\": [\n";

        for (size_t i = 0; i < results.size(); ++i) {
            const auto& r = results[i];
            const auto& doc = docs[r.docId];
            cout << "    {\n"
                 << "      \"filename\": \"" << escapeJson(doc.filename) << "\",\n"
                 << "      \"tfScore\": " << std::fixed << std::setprecision(6) << r.tfscore << ",\n"
                 << "      \"matchCount\": " << r.matchCount << ",\n"
                 << "      \"totalWords\": " << doc.totalWords << ",\n"
                 << "      \"lines\": [\n";
            for (size_t j = 0; j < r.matchedLines.size(); ++j) {
                int lineNum = r.matchedLines[j];
                cout << "        { \"lineNum\": " << (lineNum + 1)
                     << ", \"text\": \"" << escapeJson(doc.lines[lineNum]) << "\" }"
                     << (j + 1 < r.matchedLines.size() ? "," : "") << "\n";
            }
            cout << "      ]\n"
                 << "    }" << (i + 1 < results.size() ? "," : "") << "\n";
        }
        cout << "  ]\n}\n";
        return 0;
    }

    //interactive query loop
    while(true){ // continuously prompt for queries until the user types 'exit' or EOF
        cout<<"Enter a query (or 'exit' to quit): ";
        string query;
        if(!getline(cin,query) || query=="exit"){
            break; // Exit on EOF or if the user types 'exit'
        }
        vector<string> tokens=tokenizeline(query);//for the query, we will tokenize it into words and store them in the tokens vector
        if(tokens.empty()){ // If no valid words were found in the query, prompt again
            cout<<"No valid words found in the query.\n";
            continue;
        }
        if(tokens.size()==1 && (tokens[0]=="exit" || tokens[0]=="quit")){ // Check for single-word exit commands
            cout<<"Exiting the program.\n";
            break; // Exit on single-word 'exit' or 'quit'
        }
        collapseConsecutiveDuplicates(tokens); // Remove consecutive duplicate words from the query tokens
        vector<SearchResult> results = runQuery(invertedIndex, docs, tokens);
        if (results.empty()) {
            cout << "No matching documents found.\n";
            continue;
        }

        // printing the final results and origanl line snippets
        for(const auto& r:results){
            cout<<"Document: "<<docs[r.docId].filename<<"\n";
            cout<<"TF score: "<<std::fixed<<std::setprecision(6)<<r.tfscore<<"\n";
            cout<<"Total Matches: "<<r.matchCount<<"\n";
            cout<<"Matched Lines:\n";
            for(int lineNum:r.matchedLines){
                cout<<"Line "<<lineNum+1<<": "<<docs[r.docId].lines[lineNum]<<"\n"; // +1 for 1-based line number
            }
            cout<<"\n"; // Extra newline between documents
        }


    }



}

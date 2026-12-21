# Merge Sort!

In lecture notes, **merge sort** divides an array recursively using `split()` and `combine()` routines.
Benchmarks compare merge sort against merge sort on shuffled and nearly sorted inputs.
Predictable memory usage makes this divide and conquer design reliable across large files.

A classic implementation runs merge
sort cleanly in `O(n log n)` time, explaining recursion step by step for beginners.

Each subarray stops after a balanced merge
   
sort passes then rebuild order with a `merge-sort` helper function.

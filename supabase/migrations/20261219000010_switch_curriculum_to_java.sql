-- DSA Path: Switch Curriculum, Code Templates & Defaults to Java
begin;

-- Update default preferred_language for new user profiles to Java
alter table public.profiles alter column preferred_language set default 'java';

-- Update all 26 concept lessons with Java code snippets, idioms, and pitfalls
update public.concepts set
  summary = 'Measure how an algorithm''s operations and extra memory scale as input size n grows.',
  intuition = 'Big-O describes the shape of growth, not stopwatch milliseconds—doubling n doubles O(n) work, barely changes O(log n), and quadruples O(n²).',
  overview = 'Big-O notation expresses the worst-case upper bound on the number of steps (time) and extra memory (space) an algorithm needs relative to input size n, ignoring constant multipliers.',
  why_useful = 'LeetCode constraints like n <= 10⁵ immediately tell you whether an O(n²) nested loop will Time Limit Exceed (TLE) before you waste time coding it.',
  worked_example = $dsa${"title":"Checking if an array contains any duplicate","input":"nums = [4, 7, 2, 7]","trace":["Start with seen = new HashSet<>() (empty set).","Read 4 -> not in seen -> seen = {4}.","Read 7 -> not in seen -> seen = {4, 7}.","Read 2 -> not in seen -> seen = {4, 7, 2}.","Read 7 -> seen.add(7) returns false -> return true immediately!"],"output":"true (in 4 steps -> O(n) time, O(n) space)"}$dsa$::jsonb,
  when_to_use = $dsa$["Always check input size n in the problem constraints before picking an approach.","n <= 10³ allows O(n²); n <= 10⁵ usually needs O(n log n) or O(n); n <= 20 hints at O(2ⁿ) backtracking."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Count dominant loops relative to n","detail":"One loop over n items is O(n). A loop nested inside another over n items is O(n²)."},{"title":"Drop constants and smaller terms","detail":"Two separate O(n) passes (2n) simplify to O(n); O(n² + n) simplifies to O(n²)."},{"title":"Count extra memory allocations","detail":"New arrays, HashSet/HashMap collections, and recursive call stack depth count toward space complexity."}]$dsa$::jsonb,
  key_takeaways = $dsa$["O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ).","Always inspect constraints first to pick a passing complexity."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Calling `list.contains(x)` or `Arrays.copyOfRange(nums, i, j)` inside a loop without noticing it adds an extra O(n) factor.","Forgetting that recursion uses O(depth) stack memory."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.HashSet;\nimport java.util.Set;\n\nclass Solution {\n    public boolean hasDuplicate(int[] nums) {\n        Set<Integer> seen = new HashSet<>();\n        for (int num : nums) {     // Runs at most n times -> O(n)\n            if (!seen.add(num)) {  // HashSet add/lookup is O(1) avg\n                return true;\n            }\n        }\n        return false;\n    }\n}"}$dsa$::jsonb
where slug = 'big-o-notation';

update public.concepts set
  summary = 'Solve problems by delegating smaller versions of the same task until reaching a base case.',
  intuition = 'Each recursive call pauses the current method on a stack of sticky notes, solves a smaller subproblem, and resumes when the note below returns.',
  overview = 'Recursion is a method calling itself on a strictly smaller input until it hits a base case that returns directly without further calls.',
  why_useful = 'Trees, backtracking, divide-and-conquer sorting, and graph traversals are naturally nested—recursion expresses them in a few clean lines instead of manual stacks.',
  worked_example = $dsa${"title":"Tracing factorial(3) on the call stack","input":"n = 3","trace":["factorial(3) waits for 3 * factorial(2)","factorial(2) waits for 2 * factorial(1)","factorial(1) hits base case -> returns 1","factorial(2) resumes -> returns 2 * 1 = 2","factorial(3) resumes -> returns 3 * 2 = 6"],"output":"6"}$dsa$::jsonb,
  when_to_use = $dsa$["The problem can be broken into smaller self-similar subproblems (trees, subsets, Fibonacci).","Problem constraints mention nested structures or recursive definitions."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Define the base case first","detail":"Decide the simplest input (such as n <= 1 or node == null) that returns an answer directly."},{"title":"Make progress toward the base case","detail":"Each call must pass a smaller argument (n - 1, node.left, left + 1) so it eventually terminates."},{"title":"Combine the returned results","detail":"Use the subproblem return values to build the current call's answer."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Every active recursive call occupies a frame on the JVM call stack (O(depth) space).","Branching recursion without caching repeats work exponentially (O(2ⁿ))."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Forgetting the base case, causing a StackOverflowError.","Recomputing identical recursive states (e.g., naive fib(n - 1) + fib(n - 2)) instead of memoizing with a HashMap or array."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.HashMap;\nimport java.util.Map;\n\nclass Solution {\n    public int fib(int n) {\n        return fibMemo(n, new HashMap<>());\n    }\n\n    private int fibMemo(int n, Map<Integer, Integer> memo) {\n        if (n <= 1) {                    // Base case\n            return n;\n        }\n        if (memo.containsKey(n)) {       // Reuse cached subproblem\n            return memo.get(n);\n        }\n        int ans = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);\n        memo.put(n, ans);\n        return ans;\n    }\n}"}$dsa$::jsonb
where slug = 'recursion-and-call-stack';

update public.concepts set
  summary = 'Store items contiguously for O(1) indexing and precompute running totals for instant range sums.',
  intuition = 'Like numbered lockers side by side: jumping to locker #42 is instant, and subtracting day-4''s total from day-10''s total gives days 5–10 immediately.',
  overview = 'An array places elements in adjacent memory slots so reading or writing arr[i] is O(1). A prefix sum array stores cumulative totals up to each index so any subarray sum takes one subtraction.',
  why_useful = 'Prefix sums eliminate repeated inner sum loops, turning O(n²) range-sum checks into O(n) single-pass solutions.',
  worked_example = $dsa${"title":"Building a running sum array","input":"nums = [2, 5, 1, 3]","trace":["i = 0: total = 0 + 2 = 2  -> ans = [2]","i = 1: total = 2 + 5 = 7  -> ans = [2, 7]","i = 2: total = 7 + 1 = 8  -> ans = [2, 7, 8]","i = 3: total = 8 + 3 = 11 -> ans = [2, 7, 8, 11]"],"output":"[2, 7, 8, 11] (and sum of indices 1..3 is 11 - 2 = 9)"}$dsa$::jsonb,
  when_to_use = $dsa$["The problem asks for multiple subarray sums or cumulative totals across indices.","You need O(1) positional lookups across sequential data."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Keep a running total during traversal","detail":"Initialize total = 0 and add nums[i] once per step into an int[] of length nums.length."},{"title":"Query any slice [l..r] in O(1)","detail":"With prefix[0] = 0 and prefix[i + 1] = prefix[i] + nums[i], sum(l..r) = prefix[r + 1] - prefix[l]."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Index access and ArrayList end-add are O(1) amortized; inserting at index 0 is O(n).","Prefix sums trade O(n) setup for O(1) range sums."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Calling `list.remove(0)` or `list.add(0, x)` on an ArrayList inside a loop, shifting all elements in O(n) every step.","Off-by-one bugs when subtracting prefix[l - 1] at l == 0."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public int[] runningSum(int[] nums) {\n        int[] ans = new int[nums.length];\n        int total = 0;\n        for (int i = 0; i < nums.length; i++) {\n            total += nums[i];\n            ans[i] = total;\n        }\n        return ans;\n    }\n}"}$dsa$::jsonb
where slug = 'arrays-and-memory';

update public.concepts set
  summary = 'Move two indices inward or in tandem to replace nested loops in O(1) extra space.',
  intuition = 'Two people at opposite ends of a sorted shelf looking for two books summing to $20 step left when the pair is too pricey or right when it''s too cheap.',
  overview = 'Two Pointers uses two index variables (often left at 0 and right at n - 1) that advance based on a clear comparison rule until they meet.',
  why_useful = 'Turns O(n²) pair searches on sorted arrays and palindrome checks into O(n) time while using O(1) extra memory.',
  worked_example = $dsa${"title":"Sorted Two Sum for target = 9","input":"numbers = [1, 2, 4, 7, 11], target = 9","trace":["L=0 (1), R=4 (11): sum = 12 > 9 -> move R left to 3","L=0 (1), R=3 (7):  sum = 8  < 9 -> move L right to 1","L=1 (2), R=3 (7):  sum = 9 == 9 -> found [2, 4] (1-indexed)"],"output":"[2, 4]"}$dsa$::jsonb,
  when_to_use = $dsa$["Input array is sorted (or Arrays.sort is allowed) and you need pairs/triplets matching a target.","Checking palindromes, merging two sorted arrays, or maximizing container area between two boundaries."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Place pointers at starting boundaries","detail":"Set int left = 0, right = numbers.length - 1; for converging scans."},{"title":"Decide which pointer moves","detail":"Compare the pair against the goal and move the pointer that strictly eliminates impossible candidates."},{"title":"Skip duplicates if unique combinations are required","detail":"After finding a valid 3Sum triplet, advance past equal consecutive values."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Runs in O(n) time and O(1) extra space on sorted/symmetric inputs.","Always prove why moving one pointer cannot skip a valid answer."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Using while (left <= right) when two distinct indices are required (use left < right).","Forgetting to skip consecutive duplicates in 3Sum."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public int[] twoSumSorted(int[] numbers, int target) {\n        int left = 0;\n        int right = numbers.length - 1;\n        while (left < right) {\n            int curr = numbers[left] + numbers[right];\n            if (curr == target) {\n                return new int[] { left + 1, right + 1 };\n            }\n            if (curr < target) {\n                left++;\n            } else {\n                right--;\n            }\n        }\n        return new int[0];\n    }\n}"}$dsa$::jsonb
where slug = 'two-pointers-pattern';

update public.concepts set
  summary = 'Maintain a valid contiguous window [left..right] incrementally in O(n) total time.',
  intuition = 'Like looking through a train window: as you slide forward, subtract the car leaving the back and add the car entering the front instead of recounting everything.',
  overview = 'Sliding Window tracks a contiguous slice [left, right]. Expanding right adds a new item; whenever the window breaks a rule (or satisfies a minimum goal), advancing left restores validity.',
  why_useful = 'Every element enters via right once and leaves via left at most once, turning brute-force O(n²) subarray scans into O(n).',
  worked_example = $dsa${"title":"Longest substring without repeating characters","input":"s = \"abca\"","trace":["right=0 ('a'): window={'a'}, best=1","right=1 ('b'): window={'a','b'}, best=2","right=2 ('c'): window={'a','b','c'}, best=3","right=3 ('a'): duplicate! remove s.charAt(0)='a', left=1 -> add 'a' -> len=3"],"output":"3"}$dsa$::jsonb,
  when_to_use = $dsa$["The problem asks for the longest, shortest, or count of contiguous subarrays or substrings.","Adding elements grows a monotonic quantity (or breaks uniqueness/k-replacements) and shrinking left restores it."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Expand right boundary","detail":"Add nums[right] or s.charAt(right) into your window state (HashSet, sum, or frequency HashMap)."},{"title":"Shrink left while invalid","detail":"While the window constraint is violated, remove s.charAt(left) from state and increment left."},{"title":"Update best answer","detail":"Compute current window length with right - left + 1."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Window length is always right - left + 1.","Only works on contiguous subarrays/substrings."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Forgetting to remove s.charAt(left) from the window HashMap/HashSet before incrementing left.","Applying positive-only sum sliding window when negative numbers exist."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.HashSet;\nimport java.util.Set;\n\nclass Solution {\n    public int lengthOfLongestSubstring(String s) {\n        Set<Character> window = new HashSet<>();\n        int left = 0;\n        int best = 0;\n        for (int right = 0; right < s.length(); right++) {\n            char ch = s.charAt(right);\n            while (window.contains(ch)) {\n                window.remove(s.charAt(left));\n                left++;\n            }\n            window.add(ch);\n            best = Math.max(best, right - left + 1);\n        }\n        return best;\n    }\n}"}$dsa$::jsonb
where slug = 'sliding-window-pattern';

update public.concepts set
  summary = 'Compare anagrams by character counts, check palindromes in O(1) space, and build strings with StringBuilder.',
  intuition = 'Two words are anagrams if dumping their letter tiles onto a table leaves identical piles for ''a'' through ''z''.',
  overview = 'Strings in Java are immutable objects. Counting frequencies with an `int[26]` array (or `HashMap<Character, Integer>`) and scanning inward with two pointers solves anagram, palindrome, and substring matching problems cleanly.',
  why_useful = 'Frequency counting drops anagram checks from O(n log n) sorting to O(n) time and O(1) fixed-alphabet space.',
  worked_example = $dsa${"title":"Checking if 'rat' and 'tar' are anagrams","input":"s = \"rat\", t = \"tar\"","trace":["Length check: 3 == 3 -> continue.","Process pairs: (+r, -t), (+a, -a), (+t, -r).","All counts cancel out to 0 -> true!"],"output":"true"}$dsa$::jsonb,
  when_to_use = $dsa$["Problems mention anagrams, character permutations, palindromes, or letter frequencies.","Alphabet is restricted (e.g., lowercase English letters a–z)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Verify matching lengths early","detail":"Two strings of different lengths can never be anagrams."},{"title":"Count frequencies in an int[26] array or HashMap","detail":"Increment for s.charAt(i) - 'a', decrement for t.charAt(i) - 'a', or serialize counts with StringBuilder as a HashMap key to group anagrams."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Strings are immutable in Java—build results with `StringBuilder` and call `toString()` once.","Compare string contents with `.equals()`, never `==`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Repeatedly concatenating `res += ch` inside a loop (O(n²) copying instead of O(n) `StringBuilder.append`).","Using `==` to compare two `String` objects instead of `.equals()`."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public boolean isAnagram(String s, String t) {\n        if (s.length() != t.length()) {\n            return false;\n        }\n        int[] counts = new int[26];\n        for (int i = 0; i < s.length(); i++) {\n            counts[s.charAt(i) - 'a']++;\n            counts[t.charAt(i) - 'a']--;\n        }\n        for (int count : counts) {\n            if (count != 0) {\n                return false;\n            }\n        }\n        return true;\n    }\n}"}$dsa$::jsonb
where slug = 'strings-patterns';

update public.concepts set
  summary = 'Achieve O(1) average lookups for membership checks, complements, and frequency buckets.',
  intuition = 'Instead of searching every seat in a theater for someone who matches your ticket, ask the check-in desk directly if seat (target - yourValue) already arrived.',
  overview = 'A `HashSet` stores unique items for instant membership testing, while a `HashMap` stores key -> value pairs (indices, counts, or grouped lists) in average O(1) time.',
  why_useful = 'Eliminates inner linear scans—turning O(n²) pair lookups and frequency counts into fast O(n) single passes.',
  worked_example = $dsa${"title":"Two Sum complement lookup","input":"nums = [2, 7, 11], target = 9","trace":["i=0 (2): need 9 - 2 = 7. Not in seen -> seen = {2: 0}.","i=1 (7): need 9 - 7 = 2. Found in seen at index 0! Return [0, 1]."],"output":"[0, 1]"}$dsa$::jsonb,
  when_to_use = $dsa$["Problem asks for duplicates, two numbers summing to target, frequency counts, or O(n) grouping.","Array is unsorted and you can afford O(n) extra memory."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Choose HashSet vs HashMap","detail":"Use `HashSet<T>` when you only need presence; use `HashMap<K, V>` when you need indices or counts (with `getOrDefault` / `computeIfAbsent`)."},{"title":"Check complement before inserting","detail":"In Two Sum, look up `target - nums[i]` before calling `seen.put(nums[i], i)` so an element never pairs with itself."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Average O(1) lookup, insertion, and deletion with `HashMap` and `HashSet`.","Use `String`, boxed primitives, or `List<Integer>` as map keys—never raw arrays like `int[]`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Inserting `nums[i]` into the map before checking `target - nums[i]`.","Using an `int[]` directly as a `HashMap` key (Java arrays compare object identity, not contents!)."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.HashMap;\nimport java.util.Map;\n\nclass Solution {\n    public int[] twoSum(int[] nums, int target) {\n        Map<Integer, Integer> seen = new HashMap<>();\n        for (int i = 0; i < nums.length; i++) {\n            int needed = target - nums[i];\n            if (seen.containsKey(needed)) {\n                return new int[] { seen.get(needed), i };\n            }\n            seen.put(nums[i], i);\n        }\n        return new int[0];\n    }\n}"}$dsa$::jsonb
where slug = 'hash-maps-and-sets';

update public.concepts set
  summary = 'Compare O(n²) elementary sorts with O(n log n) Merge Sort and in-place Quicksort partitioning.',
  intuition = 'Merge Sort splits a messy deck down to 1-card piles and zips sorted halves together; Quicksort picks a pivot card, puts smaller cards left and bigger right, and repeats.',
  overview = 'Sorting arranges elements in order so duplicates sit next to each other, two pointers apply, and binary search works. Merge Sort guarantees O(n log n) time using O(n) merge memory; randomized Quicksort runs in O(n log n) average time in-place. Java''s `Arrays.sort` uses Dual-Pivot Quicksort for primitives and TimSort (stable) for objects.',
  why_useful = 'Many array, interval, and greedy problems become straightforward once sorted—plus understanding partitioning unlocks Quickselect and 3-way Dutch Flag sorting.',
  worked_example = $dsa${"title":"Merge Sort trace on [5, 2, 3, 1]","input":"[5, 2, 3, 1]","trace":["Split into [5, 2] and [3, 1]","Split into [5], [2] -> merge -> [2, 5]","Split into [3], [1] -> merge -> [1, 3]","Merge [2, 5] and [1, 3] with two pointers -> [1, 2, 3, 5]"],"output":"[1, 2, 3, 5]"}$dsa$::jsonb,
  when_to_use = $dsa$["Order doesn't need to be preserved by original index and O(n log n) fits constraints.","Intervals need to be merged/scheduled, or values need 3-way in-place partitioning."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Divide array in half recursively","detail":"Base case: array of length <= 1 is already sorted."},{"title":"Merge two sorted halves","detail":"Compare left[i] and right[j] and copy the smaller value first."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Merge Sort is stable and guaranteed O(n log n) worst-case.","Use `Integer.compare(a, b)` inside Java comparators instead of `a - b` to prevent overflow."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Using deterministic first-element Quicksort pivot on adversarial LeetCode tests.","Writing `(a, b) -> a[0] - b[0]` in `Arrays.sort` when negative values can cause integer overflow."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.Arrays;\n\nclass Solution {\n    public int[] mergeSort(int[] nums) {\n        if (nums.length <= 1) {\n            return nums;\n        }\n        int mid = nums.length / 2;\n        int[] left = mergeSort(Arrays.copyOfRange(nums, 0, mid));\n        int[] right = mergeSort(Arrays.copyOfRange(nums, mid, nums.length));\n        return merge(left, right);\n    }\n\n    private int[] merge(int[] left, int[] right) {\n        int[] merged = new int[left.length + right.length];\n        int i = 0, j = 0, k = 0;\n        while (i < left.length && j < right.length) {\n            if (left[i] <= right[j]) {\n                merged[k++] = left[i++];\n            } else {\n                merged[k++] = right[j++];\n            }\n        }\n        while (i < left.length) merged[k++] = left[i++];\n        while (j < right.length) merged[k++] = right[j++];\n        return merged;\n    }\n}"}$dsa$::jsonb
where slug = 'sorting-algorithms';

update public.concepts set
  summary = 'Cut sorted arrays and monotonic answer ranges in half repeatedly in O(log n).',
  intuition = 'Opening a dictionary straight to the middle lets you throw away half the pages in a single glance.',
  overview = 'Binary Search narrows an inclusive interval [left, right] by comparing the midpoint against a condition. It solves exact lookups, leftmost/rightmost duplicate boundaries, rotated sorted arrays, and monotonic answer optimization.',
  why_useful = 'Searches 1,000,000 sorted items in ~20 comparisons and turns ''minimum valid speed/capacity'' problems into clean yes/no checks.',
  worked_example = $dsa${"title":"Finding target = 7 in a sorted array","input":"nums = [1, 3, 5, 7, 9], target = 7","trace":["left=0, right=4 -> mid=2 (nums[2]=5 < 7) -> left = 3","left=3, right=4 -> mid=3 (nums[3]=7 == 7) -> return 3"],"output":"Index 3"}$dsa$::jsonb,
  when_to_use = $dsa$["Input is sorted or rotated-sorted and O(log n) time is required.","Problem asks for 'minimum possible maximum' or 'minimum speed/days' where validity is monotonic (false...false, true...true)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Maintain strict inclusive bounds [left, right]","detail":"Loop while (left <= right) and compute int mid = left + (right - left) / 2; to avoid 32-bit int overflow."},{"title":"Shrink strictly past mid","detail":"Set left = mid + 1 or right = mid - 1. For boundaries, save ans = mid before continuing inward."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Always compute `mid = left + (right - left) / 2` in Java—`(left + right) / 2` can overflow `int`.","Always update `left = mid + 1` or `right = mid - 1` inside `while (left <= right)`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Writing `left = mid` or `right = mid` under `while (left <= right)`, causing an infinite loop.","Using `<` instead of `<=` when comparing `nums[left] <= nums[mid]` in rotated arrays."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public int binarySearch(int[] nums, int target) {\n        int left = 0;\n        int right = nums.length - 1;\n        while (left <= right) {\n            int mid = left + (right - left) / 2;\n            if (nums[mid] == target) {\n                return mid;\n            }\n            if (nums[mid] < target) {\n                left = mid + 1;\n            } else {\n                right = mid - 1;\n            }\n        }\n        return -1;\n    }\n}"}$dsa$::jsonb
where slug = 'binary-search-pattern';

update public.concepts set
  summary = 'Rewire node pointers safely using dummy sentinels and Floyd''s Tortoise & Hare pointers.',
  intuition = 'Think of a scavenger hunt where each clue holds the next address—save the old address before changing where the clue points.',
  overview = 'A singly linked list connects `ListNode` objects via `.next` references rather than contiguous memory. Using a dummy head node avoids edge-case head checks when merging, and moving fast (2 steps) with slow (1 step) detects cycles and finds midpoints in O(1) space.',
  why_useful = 'Rewiring links inserts, reverses, and splits sequences in O(1) extra memory without shifting elements.',
  worked_example = $dsa${"title":"Reversing 1 -> 2 -> 3 -> null","input":"head = 1 -> 2 -> 3 -> null","trace":["prev=null, curr=1: save nxt=2, set 1.next=null, prev=1, curr=2","prev=1, curr=2: save nxt=3, set 2.next=1, prev=2, curr=3","prev=2, curr=3: save nxt=null, set 3.next=2, prev=3, curr=null"],"output":"3 -> 2 -> 1 -> null"}$dsa$::jsonb,
  when_to_use = $dsa$["Input is a ListNode chain requiring reversal, cycle check, midpoint splitting, or merging.","Constraints ask for O(1) extra space on linked structures."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Save nxt = curr.next before rewiring","detail":"Never overwrite curr.next until nxt holds the remaining list."},{"title":"Use ListNode dummy = new ListNode(0) when building lists","detail":"Append to tail = dummy and return dummy.next at the end."},{"title":"Guard fast and fast.next for 2x pointers","detail":"Run `while (fast != null && fast.next != null)` so advancing two steps never throws NullPointerException."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Dummy sentinel nodes eliminate empty-head edge cases.","Fast/Slow pointers locate midpoints and cycles in O(1) space."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Losing the tail of the list by forgetting `ListNode nxt = curr.next;`.","Forgetting to set `midPrev.next = null;` when splitting a list, creating an infinite cycle."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class ListNode {\n    int val;\n    ListNode next;\n    ListNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    public ListNode reverseList(ListNode head) {\n        ListNode prev = null;\n        ListNode curr = head;\n        while (curr != null) {\n            ListNode nxt = curr.next;\n            curr.next = prev;\n            prev = curr;\n            curr = nxt;\n        }\n        return prev;\n    }\n}"}$dsa$::jsonb
where slug = 'linked-lists-fast-slow';

update public.concepts set
  summary = 'Process nested brackets in LIFO order and resolve next-greater queries in O(n) with ArrayDeque.',
  intuition = 'A stack of plates pops the newest plate first; a monotonic stack pops smaller plates underneath whenever a bigger plate arrives.',
  overview = 'A Stack follows Last-In, First-Out (LIFO). In Java, prefer `Deque<Integer> stack = new ArrayDeque<>()` over the legacy synchronized `Stack` class. Beyond matching parentheses, a Monotonic Stack keeps waiting indices in sorted order—resolving next-greater queries in O(n) total time.',
  why_useful = 'Replaces O(n²) ''look ahead for the next warmer/larger bar'' scans with a single linear pass.',
  worked_example = $dsa${"title":"Daily Temperatures on [73, 74, 71, 75]","input":"temps = [73, 74, 71, 75]","trace":["i=0 (73): push 0 -> stack=[0]","i=1 (74): 74 > 73 -> pop 0, ans[0]=1-0=1 -> push 1 -> stack=[1]","i=2 (71): 71 <= 74 -> push 2 -> stack=[1, 2]","i=3 (75): pops 2 (ans[2]=1), pops 1 (ans[1]=2) -> push 3"],"output":"[1, 2, 1, 0]"}$dsa$::jsonb,
  when_to_use = $dsa$["Matching nested brackets, parsing expressions, or tracking undo history.","Finding the 'next greater', 'next warmer', or 'previous smaller' element."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Store indices rather than values in Monotonic Stack","detail":"Indices let you look up temps[idx] AND compute index distance i - idx."},{"title":"Pop while current breaks monotonic order","detail":"Each index enters and leaves the stack at most once -> O(n) total."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Use `ArrayDeque` for fast, unsynchronized O(1) `push`/`pop`/`peek`.","In Valid Parentheses, always finish with `return stack.isEmpty();`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Calling `stack.peek()` or `stack.pop()` without checking `!stack.isEmpty()` first (throws `NoSuchElementException`).","Using legacy `java.util.Stack` when `ArrayDeque` is faster and recommended."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.ArrayDeque;\nimport java.util.Deque;\n\nclass Solution {\n    public int[] dailyTemperatures(int[] temps) {\n        int[] ans = new int[temps.length];\n        Deque<Integer> stack = new ArrayDeque<>(); // Indices waiting for warmer day\n        for (int i = 0; i < temps.length; i++) {\n            while (!stack.isEmpty() && temps[i] > temps[stack.peek()]) {\n                int prev = stack.pop();\n                ans[prev] = i - prev;\n            }\n            stack.push(i);\n        }\n        return ans;\n    }\n}"}$dsa$::jsonb
where slug = 'stacks-and-monotonic-stack';

update public.concepts set
  summary = 'Manage FIFO event windows and track sliding-window maximums in O(n) using Java ArrayDeque.',
  intuition = 'Like a line at a ticket window—front leaves first. A Monotonic Deque also kicks out weaker older candidates from the back when a stronger newcomer enters.',
  overview = 'A Queue enforces First-In, First-Out (FIFO). Java''s `ArrayDeque` supports O(1) `offerLast`/`pollFirst`/`pollLast` at both ends. A Monotonic Decreasing Deque keeps sliding-window candidate indices sorted so `dq.peekFirst()` is always the current window''s maximum.',
  why_useful = 'Powers Breadth-First Search, sliding rate limiters, and solves Sliding Window Maximum in O(n) instead of O(n · k).',
  worked_example = $dsa${"title":"Sliding Window Maximum (k = 3) on [1, 3, -1, -3, 5]","input":"nums = [1, 3, -1, -3, 5], k = 3","trace":["i=0 (1): dq=[0]","i=1 (3): 3>=1 poll 0, dq=[1]","i=2 (-1): dq=[1, 2] -> window [1,3,-1] max=nums[1]=3","i=3 (-3): dq=[1, 2, 3] -> window [3,-1,-3] max=nums[1]=3","i=4 (5): pollFirst expired 1, pollLast 3,2 (<5), dq=[4] -> max=nums[4]=5"],"output":"[3, 3, 5]"}$dsa$::jsonb,
  when_to_use = $dsa$["Level-by-level traversal (BFS) or expiring time-window streams (last 3000ms).","Need the maximum or minimum of every fixed-size sliding window in O(n)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Expire out-of-window index from the front","detail":"If `!dq.isEmpty() && dq.peekFirst() <= i - k`, call `dq.pollFirst()`."},{"title":"Maintain descending order from the back","detail":"Call `dq.pollLast()` while `nums[dq.peekLast()] <= nums[i]`, then `dq.offerLast(i)`."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Use `ArrayDeque` for O(1) `pollFirst()`—never `ArrayList.remove(0)`.","Store indices in monotonic deques so window expiration is exact."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Calling `ArrayList.remove(0)` (O(n) shift per step) instead of `ArrayDeque.pollFirst()`.","Recording outputs before `i >= k - 1` when the first window isn't full yet."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.ArrayDeque;\nimport java.util.Deque;\n\nclass Solution {\n    public int[] maxSlidingWindow(int[] nums, int k) {\n        Deque<Integer> dq = new ArrayDeque<>();\n        int[] res = new int[nums.length - k + 1];\n        for (int i = 0; i < nums.length; i++) {\n            if (!dq.isEmpty() && dq.peekFirst() <= i - k) {\n                dq.pollFirst();\n            }\n            while (!dq.isEmpty() && nums[dq.peekLast()] <= nums[i]) {\n                dq.pollLast();\n            }\n            dq.offerLast(i);\n            if (i >= k - 1) {\n                res[i - k + 1] = nums[dq.peekFirst()];\n            }\n        }\n        return res;\n    }\n}"}$dsa$::jsonb
where slug = 'queues-and-monotonic-deque';

update public.concepts set
  summary = 'Explore all valid choices systematically using the Choose -> Explore -> Unchoose template.',
  intuition = 'Walk a maze with chalk: step down a branch (Choose), explore it (Explore), and erase your step back to the junction (Unchoose) before trying the next door.',
  overview = 'Backtracking runs DFS over an implicit decision tree of partial solutions. When a partial path violates constraints, prune early. Passing a `start` index prevents duplicate subsets/combinations, while a `boolean[] used` array orders permutations.',
  why_useful = 'Provides one reusable 10-line template that solves subsets, combinations, permutations, N-Queens, and word search.',
  worked_example = $dsa${"title":"Generating all subsets of [1, 2]","input":"nums = [1, 2]","trace":["dfs(start=0): save []","Choose 1 -> dfs(1): save [1]","Choose 2 -> dfs(2): save [1, 2] -> Unchoose 2","Back at start=0 -> Unchoose 1 -> Choose 2 -> dfs(2): save [2]"],"output":"[[], [1], [1, 2], [2]]"}$dsa$::jsonb,
  when_to_use = $dsa$["Problem asks for 'all possible subsets / combinations / permutations / valid arrangements'.","Input constraint n is small (typically n <= 15 or n <= 20)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Draw the choice at each level","detail":"Loop `for (int i = start; i < nums.length; i++)` for combinations/subsets, or `0..n-1` with `boolean[] used` for permutations."},{"title":"Copy path on capture and undo after recurse","detail":"Call `res.add(new ArrayList<>(path));`, then `path.remove(path.size() - 1);` after the recursive call returns."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Always capture `new ArrayList<>(path)`—never the mutable `path` reference.","Sort candidates when pruning duplicates or stopping early when `remaining < 0`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Doing `res.add(path)` instead of `res.add(new ArrayList<>(path))`, leaving empty lists at the end.","Forgetting to undo `path.remove(path.size() - 1)` or `used[i] = false`."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.ArrayList;\nimport java.util.List;\n\nclass Solution {\n    public List<List<Integer>> subsets(int[] nums) {\n        List<List<Integer>> res = new ArrayList<>();\n        dfs(0, nums, new ArrayList<>(), res);\n        return res;\n    }\n\n    private void dfs(int start, int[] nums, List<Integer> path, List<List<Integer>> res) {\n        res.add(new ArrayList<>(path));\n        for (int i = start; i < nums.length; i++) {\n            path.add(nums[i]);                    // Choose\n            dfs(i + 1, nums, path, res);          // Explore\n            path.remove(path.size() - 1);         // Unchoose\n        }\n    }\n}"}$dsa$::jsonb
where slug = 'backtracking-decision-trees';

update public.concepts set
  summary = 'Navigate trees recursively with DFS (Pre/In/Post-order) or level-by-level with Queue BFS.',
  intuition = 'DFS dives down one lineage to the leaves before backtracking; BFS sweeps horizontally across each generation level by level.',
  overview = 'Each binary tree `TreeNode` has at most two children (`left` and `right`). Post-order DFS computes child heights bottom-up so parent nodes derive both max depth (`1 + Math.max(left, right)`) and diameter (`Math.max(best, left + right)`) in one O(n) pass. BFS uses an `ArrayDeque` and snapshots `q.size()` per level.',
  why_useful = 'Hierarchical data—DOM trees, file systems, ASTs, and decision structures—depend on clean DFS/BFS traversals.',
  worked_example = $dsa${"title":"Computing depth and diameter on [1 -> (2, 3), 2 -> (4, 5)]","input":"root = 1, left = 2 (children 4, 5), right = 3","trace":["Leaves 4, 5, 3 each have depth 1.","Node 2: left=1, right=1 -> candidate diameter=2, returns depth=2.","Node 1: left=2, right=1 -> candidate diameter=2+1=3, returns depth=3."],"output":"Max Depth = 3, Diameter = 3 edges"}$dsa$::jsonb,
  when_to_use = $dsa$["Problem involves TreeNode with left/right references asking for depth, diameter, symmetry, or paths.","Asked for level-by-level grouping or minimum depth -> use ArrayDeque BFS."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Choose DFS vs BFS","detail":"Use recursive DFS for subtree height/diameter; use `ArrayDeque` BFS for level order."},{"title":"Return height while updating diameter field","detail":"At each node compute left = depth(node.left), right = depth(node.right), update best = Math.max(best, left + right), and return 1 + Math.max(left, right)."}]$dsa$::jsonb,
  key_takeaways = $dsa$["DFS uses O(h) recursion space; BFS uses O(width) queue space.","Bottom-up DFS calculates diameter in O(n) instead of O(n²)."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Recomputing height inside every node for Diameter, making runtime O(n²).","Forgetting `int size = q.size();` snapshot before looping over a BFS level."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class TreeNode {\n    int val;\n    TreeNode left, right;\n    TreeNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    private int best = 0;\n\n    public int diameterOfBinaryTree(TreeNode root) {\n        best = 0;\n        depth(root);\n        return best;\n    }\n\n    private int depth(TreeNode node) {\n        if (node == null) {\n            return 0;\n        }\n        int left = depth(node.left);\n        int right = depth(node.right);\n        best = Math.max(best, left + right);\n        return 1 + Math.max(left, right);\n    }\n}"}$dsa$::jsonb
where slug = 'binary-trees-dfs-bfs';

update public.concepts set
  summary = 'Use strict long ancestor bounds (low, high) and sorted In-Order traversals on BSTs.',
  intuition = 'A BST freezes Binary Search into tree pointers—every left descendant is strictly smaller and every right descendant is strictly larger.',
  overview = 'In a valid BST, every value in the entire left subtree must be `< node.val`, and every value in the entire right subtree must be `> node.val`. Passing `(long low, long high)` bounds down validates this invariant safely even at `Integer.MIN_VALUE` and `Integer.MAX_VALUE`.',
  why_useful = 'Enables O(h) search, LCA lookup without parent pointers, and O(h + k) Kth-smallest queries without sorting.',
  worked_example = $dsa${"title":"Validating root=5, left=1, right=4","input":"5 -> (left: 1, right: 4)","trace":["Root 5 checked in (-inf, +inf) -> valid.","Left child 1 checked in (-inf, 5) -> valid.","Right child 4 checked in (5, +inf) -> 4 <= 5 -> invalid!"],"output":"false"}$dsa$::jsonb,
  when_to_use = $dsa$["Problem specifies a Binary Search Tree (BST) rather than a general binary tree.","Asked for Kth smallest element, BST validation, or Lowest Common Ancestor in a BST."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Pass inherited (long low, long high) bounds top-down","detail":"Left child narrows `high = node.val`; right child narrows `low = node.val`."},{"title":"Walk In-Order (Left -> Node -> Right) for sorted order","detail":"Stop as soon as k nodes have been visited for Kth Smallest."}]$dsa$::jsonb,
  key_takeaways = $dsa$["In-Order traversal of any BST produces sorted ascending values.","Use `long` sentinel bounds in Java so nodes equal to `Integer.MIN_VALUE` or `Integer.MAX_VALUE` pass."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Only checking immediate children (`left.val < root.val < right.val`) misses invalid deep grandchildren.","Using `Integer.MIN_VALUE` / `Integer.MAX_VALUE` as exclusive bounds instead of `Long.MIN_VALUE` / `Long.MAX_VALUE`."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class TreeNode {\n    int val;\n    TreeNode left, right;\n    TreeNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    public boolean isValidBST(TreeNode root) {\n        return validate(root, Long.MIN_VALUE, Long.MAX_VALUE);\n    }\n\n    private boolean validate(TreeNode node, long low, long high) {\n        if (node == null) {\n            return true;\n        }\n        if (node.val <= low || node.val >= high) {\n            return false;\n        }\n        return validate(node.left, low, node.val)\n            && validate(node.right, node.val, high);\n    }\n}"}$dsa$::jsonb
where slug = 'binary-search-trees';

update public.concepts set
  summary = 'Peek the smallest or largest item in O(1) and push/pop priorities in O(log k) with Java PriorityQueue.',
  intuition = 'To track the top 3 marathon times without storing everyone, keep a 3-slot Min Heap and evict the slowest of the 3 whenever a faster runner crosses.',
  overview = 'A Binary Heap is a complete tree stored in an array where parents are smaller than children (Min Heap). Java''s `PriorityQueue<Integer>` is a Min Heap by default—maintaining size K gives the Kth Largest element at `minHeap.peek()` in O(n log k) time.',
  why_useful = 'Powers Top-K streaming queries, K-way list merges, task scheduling, and Dijkstra''s shortest path.',
  worked_example = $dsa${"title":"Finding 3rd largest in stream [4, 5, 8, 2]","input":"nums = [4, 5, 8, 2], k = 3","trace":["offer 4, 5, 8 -> heap=[4, 5, 8] (size 3, peek=4)","offer 2 -> heap=[2, 4, 5, 8] (size 4 > 3) -> poll 2 -> heap=[4, 5, 8]","Return minHeap.peek() = 4 (3rd largest!)"],"output":"4"}$dsa$::jsonb,
  when_to_use = $dsa$["Problem asks for Kth largest/smallest, Top-K frequent, median of stream, or merging K sorted lists.","You repeatedly need the current minimum/maximum while inserting dynamically."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Keep heap size capped at k","detail":"Call `minHeap.offer(num)`; if `minHeap.size() > k`, call `minHeap.poll()` to discard the smallest."},{"title":"Use Collections.reverseOrder() for a Max Heap in Java","detail":"Write `new PriorityQueue<>(Collections.reverseOrder())` or `(a, b) -> Integer.compare(b, a)` instead of negating ints."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Top-K Largest uses a size-K Min Heap; Top-K Smallest uses a size-K Max Heap.","Peek O(1), `offer`/`poll` O(log k)."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Using a Max Heap of size n when a size-k Min Heap saves both time and memory.","Writing comparator `(a, b) -> b - a`, which overflows on extreme integers (always use `Integer.compare(b, a)`)."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.PriorityQueue;\n\nclass Solution {\n    public int findKthLargest(int[] nums, int k) {\n        PriorityQueue<Integer> minHeap = new PriorityQueue<>();\n        for (int num : nums) {\n            minHeap.offer(num);\n            if (minHeap.size() > k) {\n                minHeap.poll();\n            }\n        }\n        return minHeap.peek();\n    }\n}"}$dsa$::jsonb
where slug = 'heaps-and-priority-queues';

update public.concepts set
  summary = 'Traverse networks and 2D grids safely without infinite loops using a visited boolean array or HashSet.',
  intuition = 'Unlike trees, graphs can loop in circles—always mark a room visited the moment you step toward it so you never walk in circles.',
  overview = 'Graphs store vertices and edges as adjacency lists (`List<List<Integer>>` or `Map<Integer, List<Integer>>`) or implicit 2D `char[][]` grids. DFS explores connected components recursively; BFS spreads outward in waves via `ArrayDeque` to find shortest unweighted distances.',
  why_useful = 'Models maps, social networks, grids, and state transitions where edges connect arbitrarily.',
  worked_example = $dsa${"title":"Counting islands on a 2x3 grid","input":"grid = [['1','1','0'], ['0','0','1']]","trace":["(0,0) is '1' -> islands=1 -> DFS sinks (0,0) and (0,1) to '0'","(1,2) is '1' -> islands=2 -> DFS sinks (1,2) to '0'"],"output":"2 islands"}$dsa$::jsonb,
  when_to_use = $dsa$["2D grid flood fill, connected islands, cloning graphs, or shortest steps without edge weights.","Simultaneous spreading from multiple sources (Multi-Source BFS)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Mark visited on enqueue in BFS","detail":"Record a node as visited immediately when calling `q.offer(...)`—not when polling."},{"title":"Iterate 4 grid directions cleanly","detail":"Loop over `static final int[][] DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};` and check bounds first."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Graph BFS and DFS run in O(V + E) time.","Multi-source BFS enqueues all initial sources at step 0."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Marking nodes visited on poll instead of offer in BFS, causing duplicate queue entries and TLE.","Comparing grid characters with double quotes `\"1\"` instead of single-quoted char `'1'`."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    private static final int[][] DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};\n\n    public int numIslands(char[][] grid) {\n        int rows = grid.length;\n        int cols = grid[0].length;\n        int islands = 0;\n\n        for (int r = 0; r < rows; r++) {\n            for (int c = 0; c < cols; c++) {\n                if (grid[r][c] == '1') {\n                    islands++;\n                    dfs(grid, r, c);\n                }\n            }\n        }\n        return islands;\n    }\n\n    private void dfs(char[][] grid, int r, int c) {\n        if (r < 0 || c < 0 || r >= grid.length || c >= grid[0].length || grid[r][c] != '1') {\n            return;\n        }\n        grid[r][c] = '0';\n        for (int[] d : DIRS) {\n            dfs(grid, r + d[0], c + d[1]);\n        }\n    }\n}"}$dsa$::jsonb
where slug = 'graphs-bfs-dfs';

update public.concepts set
  summary = 'Order prerequisites with Kahn''s algorithm, detect directed cycles, and run Dijkstra for weighted paths.',
  intuition = 'Take courses with zero unmet prerequisites first; each finished course reduces waiting neighbors'' prerequisite counts until all unlock—or a cycle gets stuck.',
  overview = 'Kahn''s Topological Sort tracks incoming edge counts (`indegree[]`) in a directed graph: processing fewer than V nodes proves a cycle exists. For weighted graphs with non-negative weights, Dijkstra uses a `PriorityQueue<int[]>` Min Heap to settle shortest paths greedily.',
  why_useful = 'Solves dependency scheduling, build orders, deadlock detection, and network routing delays.',
  worked_example = $dsa${"title":"Course Schedule: 2 courses, [1, 0] (0 before 1)","input":"numCourses = 2, prerequisites = [[1, 0]]","trace":["adj[0] = [1], indegree = [0, 1]","Queue starts with [0] (indegree 0)","Poll 0 (taken=1) -> decrement indegree[1] to 0 -> offer 1","Poll 1 (taken=2) -> taken == 2 -> true!"],"output":"true"}$dsa$::jsonb,
  when_to_use = $dsa$["Directed dependencies, prerequisites, or 'can finish all tasks' -> Kahn's Topological Sort.","Weighted graph asking for minimum time/cost with positive edge weights -> Dijkstra."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Build adjacency list and indegree array","detail":"For `[course, prereq]`, add directed edge `prereq -> course` and increment `indegree[course]++`."},{"title":"Poll 0-indegree nodes via BFS","detail":"Decrement neighbors' indegree; enqueue any neighbor reaching 0."}]$dsa$::jsonb,
  key_takeaways = $dsa$["If processed count < V, the directed graph contains a cycle.","Dijkstra runs in O(E log V) for non-negative weights."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Reversing edge direction when reading `[course, prereq]` pairs.","Using Dijkstra when edges can have negative weights."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.ArrayDeque;\nimport java.util.ArrayList;\nimport java.util.Deque;\nimport java.util.List;\n\nclass Solution {\n    public boolean canFinish(int numCourses, int[][] prerequisites) {\n        List<List<Integer>> adj = new ArrayList<>();\n        for (int i = 0; i < numCourses; i++) {\n            adj.add(new ArrayList<>());\n        }\n        int[] indegree = new int[numCourses];\n        for (int[] edge : prerequisites) {\n            int course = edge[0], pre = edge[1];\n            adj.get(pre).add(course);\n            indegree[course]++;\n        }\n\n        Deque<Integer> q = new ArrayDeque<>();\n        for (int i = 0; i < numCourses; i++) {\n            if (indegree[i] == 0) {\n                q.offer(i);\n            }\n        }\n\n        int taken = 0;\n        while (!q.isEmpty()) {\n            int curr = q.poll();\n            taken++;\n            for (int nxt : adj.get(curr)) {\n                if (--indegree[nxt] == 0) {\n                    q.offer(nxt);\n                }\n            }\n        }\n        return taken == numCourses;\n    }\n}"}$dsa$::jsonb
where slug = 'topological-sort-and-union-find';

update public.concepts set
  summary = 'Merge groups dynamically and detect undirected cycles in nearly O(1) per operation.',
  intuition = 'When two companies merge, one CEO reports to the other; path compression lets every worker jump directly to the top CEO next time.',
  overview = 'Disjoint Set Union (DSU) maintains disjoint groups using `int[] parent` and `int[] rank` arrays. `find(x)` flattens paths toward the root representative, while `union(a, b)` attaches the shorter tree under the taller one.',
  why_useful = 'Tracks connected components dynamically as edges arrive and flags undirected cycle edges immediately without re-running DFS.',
  worked_example = $dsa${"title":"Detecting redundant edge in triangle [[1,2],[1,3],[2,3]]","input":"edges = [[1,2], [1,3], [2,3]]","trace":["union(1, 2): roots 1 != 2 -> merge -> parent[2]=1","union(1, 3): roots 1 != 3 -> merge -> parent[3]=1","union(2, 3): find(2)=1 == find(3)=1 -> already connected! Return [2,3]."],"output":"[2, 3]"}$dsa$::jsonb,
  when_to_use = $dsa$["Undirected edges arrive dynamically and you ask 'are A and B connected?' or 'which edge forms a cycle?'.","Counting connected provinces/components or implementing Kruskal's MST."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Path compression inside find(x)","detail":"Recursively assign `parent[x] = find(parent[x]);` when `parent[x] != x`."},{"title":"Union by rank","detail":"Compare roots `ra = find(a)` and `rb = find(b)`. If equal, return false (cycle); else attach smaller rank under larger."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Path compression + union by rank runs in amortized O(α(n)) ≈ O(1).","`union(a, b)` returning false detects undirected cycles cleanly."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Connecting `parent[a] = b` instead of connecting their roots `ra` and `rb`."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class UnionFind {\n    private final int[] parent;\n    private final int[] rank;\n\n    public UnionFind(int n) {\n        parent = new int[n];\n        rank = new int[n];\n        for (int i = 0; i < n; i++) {\n            parent[i] = i;\n        }\n    }\n\n    public int find(int x) {\n        if (parent[x] != x) {\n            parent[x] = find(parent[x]);\n        }\n        return parent[x];\n    }\n\n    public boolean union(int a, int b) {\n        int ra = find(a);\n        int rb = find(b);\n        if (ra == rb) {\n            return false;\n        }\n        if (rank[ra] < rank[rb]) {\n            int tmp = ra;\n            ra = rb;\n            rb = tmp;\n        }\n        parent[rb] = ra;\n        if (rank[ra] == rank[rb]) {\n            rank[ra]++;\n        }\n        return true;\n    }\n}"}$dsa$::jsonb
where slug = 'disjoint-set-union';

update public.concepts set
  summary = 'Pick the locally best option (such as earliest ending interval) when no future trade-off can beat it.',
  intuition = 'To fit the most meetings into one room, always pick the meeting that finishes earliest so the room opens up as soon as possible.',
  overview = 'Greedy algorithms commit to the best immediate choice without backtracking. Sorting intervals with `Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]))` handles merging overlaps, sorting by `a[1]` maximizes non-overlapping intervals, and Kadane''s algorithm discards negative subarray prefixes.',
  why_useful = 'Achieves O(n) or O(n log n) solutions without building a full Dynamic Programming table.',
  worked_example = $dsa${"title":"Maximum Subarray (Kadane's) on [-2, 1, -3, 4, -1, 2]","input":"nums = [-2, 1, -3, 4, -1, 2]","trace":["-2 -> curr=-2, best=-2","1  -> curr=Math.max(1, -2+1)=1, best=1 (dropped negative prefix!)","-3 -> curr=-2, best=1","4  -> curr=4, best=4","-1 -> curr=3, best=4; then 2 -> curr=5, best=5"],"output":"5 (subarray [4, -1, 2])"}$dsa$::jsonb,
  when_to_use = $dsa$["Intervals problem (merge, schedule, remove minimum overlaps) after sorting by start or end.","Optimization where discarding a worse prefix strictly helps (Kadane's, Jump Game reachability)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Choose the right interval sort key","detail":"Sort by `start` (`a[0]`) to merge overlaps; sort by `end` (`a[1]`) when picking non-overlapping intervals."},{"title":"Sanity-check with a small counterexample","detail":"Verify whether an early greedy choice could block a better later combination (if yes, use DP instead)."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Kadane's resets `curr = Math.max(num, curr + num)` in O(1) space.","Interval scheduling sorts by finish time ascending with `Integer.compare`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Sorting by start time instead of end time on Non-overlapping Intervals."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public int maxSubArray(int[] nums) {\n        int curr = nums[0];\n        int best = nums[0];\n        for (int i = 1; i < nums.length; i++) {\n            curr = Math.max(nums[i], curr + nums[i]);\n            best = Math.max(best, curr);\n        }\n        return best;\n    }\n}"}$dsa$::jsonb
where slug = 'greedy-algorithms';

update public.concepts set
  summary = 'Save answers to overlapping subproblems instead of recomputing them exponentially.',
  intuition = 'If someone asks for 1+1+1+1+1 (=5) and then writes ''+ 1'', you remember 5 and say 6 instead of recounting from scratch.',
  overview = 'Dynamic Programming applies when optimal answers build from optimal sub-answers that overlap repeatedly. Define what `dp[i]` means in plain words, write the recurrence transition and base cases, then compute top-down (memoization with `Integer[]` or `HashMap`) or bottom-up (tabulation `int[]`).',
  why_useful = 'Reduces exponential O(2ⁿ) recursive searches down to fast polynomial O(n) or O(n²) table scans.',
  worked_example = $dsa${"title":"House Robber on [2, 7, 9, 3]","input":"nums = [2, 7, 9, 3]","trace":["Start: rob1=0, rob2=0","House 2: best=Math.max(0, 2+0)=2  -> rob1=0, rob2=2","House 7: best=Math.max(2, 7+0)=7  -> rob1=2, rob2=7","House 9: best=Math.max(7, 9+2)=11 -> rob1=7, rob2=11","House 3: best=Math.max(11, 3+7)=11 -> return 11"],"output":"11 (houses 2 + 9)"}$dsa$::jsonb,
  when_to_use = $dsa$["Asked for 'number of ways', 'minimum/maximum cost', or 'can we reach target' where greedy counterexamples fail.","Choices at index i depend on solutions at i - 1, i - 2, or two string prefixes (i, j)."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Write the state definition first","detail":"Example: `dp[i]` = max loot considering houses `0..i`."},{"title":"Write transition and base case","detail":"`dp[i] = Math.max(dp[i - 1], nums[i] + dp[i - 2])` (skip vs rob)."},{"title":"Compress memory when possible","detail":"When `dp[i]` only reads `i - 1` and `i - 2`, keep two variables (`rob1`, `rob2`) in O(1) space."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Top-Down = Recursion + Cache (`Integer[] memo`); Bottom-Up = Loop filling `int[] dp`.","Never code loops before stating what `dp[state]` represents."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Allocating size n instead of n + 1 when index 0 represents empty input or amount 0."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public int rob(int[] nums) {\n        int rob1 = 0;\n        int rob2 = 0;\n        for (int money : nums) {\n            int best = Math.max(rob2, money + rob1);\n            rob1 = rob2;\n            rob2 = best;\n        }\n        return rob2;\n    }\n}"}$dsa$::jsonb
where slug = 'dynamic-programming-1d-2d';

update public.concepts set
  summary = 'Solve subset-sum (0/1 Knapsack), unbounded Coin Change, and 2D Longest Common Subsequence tables.',
  intuition = 'In 0/1 Knapsack each item is used at most once, so fill capacities backward; in Coin Change coins are unlimited, so fill amounts forward.',
  overview = 'Knapsack DP tracks whether/how a target sum is reached using a set of items. 2D Subsequence DP aligns prefixes `s1.substring(0, i)` and `s2.substring(0, j)` by matching characters (`1 + dp[i - 1][j - 1]`) or skipping one character (`Math.max(dp[i - 1][j], dp[i][j - 1])`).',
  why_useful = 'Covers the two largest intermediate DP problem families: target-sum partitions/coins and string similarity.',
  worked_example = $dsa${"title":"Coin Change for coins = [1, 2, 5], amount = 6","input":"coins = [1, 2, 5], amount = 6","trace":["dp[0]=0; dp[1]=1 (1); dp[2]=1 (2); dp[3]=2 (2+1)","dp[4]=2 (2+2); dp[5]=1 (5); dp[6]=Math.min(1+dp[5], Math.min(1+dp[4], 1+dp[1])) = 2 (5+1)"],"output":"2 coins"}$dsa$::jsonb,
  when_to_use = $dsa$["Choosing items/coins to hit an exact target sum (0/1 subset vs unlimited reuse).","Comparing two strings for longest common subsequence or edit steps."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Pick loop direction carefully for 1D Knapsack","detail":"Iterate downward (`for (int t = target; t >= num; t--)`) for 0/1 Knapsack; upward (`for (int a = coin; a <= amount; a++)`) for Unbounded."},{"title":"Build new int[m + 1][n + 1] for 2D string DP","detail":"Row 0 and column 0 represent empty prefixes initialized to 0 automatically in Java."}]$dsa$::jsonb,
  key_takeaways = $dsa$["0/1 Knapsack loops capacity backward; Unbounded loops forward.","2D LCS transitions: match -> `1 + diag`, mismatch -> `Math.max(top, left)`."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Looping capacity forward in 0/1 Knapsack and accidentally reusing the same element multiple times."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.Arrays;\n\nclass Solution {\n    public int coinChange(int[] coins, int amount) {\n        int[] dp = new int[amount + 1];\n        Arrays.fill(dp, amount + 1);\n        dp[0] = 0;\n        for (int a = 1; a <= amount; a++) {\n            for (int coin : coins) {\n                if (coin <= a) {\n                    dp[a] = Math.min(dp[a], 1 + dp[a - coin]);\n                }\n            }\n        }\n        return dp[amount] > amount ? -1 : dp[amount];\n    }\n}"}$dsa$::jsonb
where slug = 'knapsack-and-subsequences';

update public.concepts set
  summary = 'Store words character-by-character along tree paths for O(L) prefix search and wildcard lookup.',
  intuition = 'Share common hallways: ''cat'', ''car'', and ''cart'' all walk down ''c -> a'', with an end-of-word marker wherever a full word finishes.',
  overview = 'A Trie stores strings as paths from a root `TrieNode` where each edge represents a character and each node tracks a `boolean isEnd` flag. Inserting or querying a word takes time proportional only to word length L.',
  why_useful = 'Powers autocomplete, prefix matching, wildcard dictionary search, and fast word-board pruning.',
  worked_example = $dsa${"title":"Inserting 'app' then 'apple', querying startsWith('ap') and search('ap')","input":"insert(\"app\"), insert(\"apple\")","trace":["Walk 'a' -> 'p' -> 'p' (isEnd=true) -> 'l' -> 'e' (isEnd=true)","startsWith(\"ap\"): reaches 'p' node -> true","search(\"ap\"): reaches 'p' node, but isEnd is false -> false"],"output":"startsWith=true, search=false"}$dsa$::jsonb,
  when_to_use = $dsa$["Asked to design autocomplete, prefix search, word dictionary with '.' wildcards, or match many words on a grid."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Define TrieNode with HashMap (or TrieNode[26]) and boolean isEnd","detail":"Use `TrieNode[26]` for lowercase-only speed or `Map<Character, TrieNode>` for arbitrary Unicode characters."},{"title":"Check isEnd only for exact search","detail":"Prefix queries (`startsWith`) return true as soon as all characters exist in the path."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Insert, exact search, and prefix search all run in O(L) time.","`isEnd` separates complete words from prefixes."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Forgetting to check `node.isEnd` in `search()`, causing prefixes to count as full words."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.HashMap;\nimport java.util.Map;\n\nclass Trie {\n    private static class TrieNode {\n        Map<Character, TrieNode> children = new HashMap<>();\n        boolean isEnd = false;\n    }\n\n    private final TrieNode root = new TrieNode();\n\n    public void insert(String word) {\n        TrieNode node = root;\n        for (int i = 0; i < word.length(); i++) {\n            node = node.children.computeIfAbsent(word.charAt(i), k -> new TrieNode());\n        }\n        node.isEnd = true;\n    }\n\n    public boolean search(String word) {\n        TrieNode node = walk(word);\n        return node != null && node.isEnd;\n    }\n\n    public boolean startsWith(String prefix) {\n        return walk(prefix) != null;\n    }\n\n    private TrieNode walk(String s) {\n        TrieNode node = root;\n        for (int i = 0; i < s.length(); i++) {\n            node = node.children.get(s.charAt(i));\n            if (node == null) {\n                return null;\n            }\n        }\n        return node;\n    }\n}"}$dsa$::jsonb
where slug = 'tries-prefix-trees';

update public.concepts set
  summary = 'Use XOR cancellation, unsigned shifts, and n & (n - 1) bit-clearing for O(1)-space solutions.',
  intuition = 'XOR acts like toggling a light switch twice: flipping the same number twice cancels to 0 (`x ^ x = 0`), leaving any unpaired value alone.',
  overview = 'Bitwise operators inspect and manipulate binary bits directly. Essential identities include `x ^ x = 0`, `x ^ 0 = x`, `(n & 1)` for parity, and `n & (n - 1)` to clear the lowest set 1-bit. In Java, `int` is fixed 32-bit signed two''s complement—use `>>>` for logical unsigned right shift.',
  why_useful = 'Finds unique unpaired elements in O(1) memory, counts bits in O(set bits), and represents small subsets as integer bitmasks.',
  worked_example = $dsa${"title":"Finding the single unpaired number in [4, 1, 2, 1, 2]","input":"nums = [4, 1, 2, 1, 2]","trace":["0 ^ 4 = 4","4 ^ 1 ^ 2 ^ 1 ^ 2 = 4 ^ (1^1) ^ (2^2) = 4 ^ 0 ^ 0 = 4"],"output":"4"}$dsa$::jsonb,
  when_to_use = $dsa$["Every number appears twice except one (or missing number 0..n), and O(1) space is required.","Counting 1-bits, testing powers of two (`n > 0 && (n & (n - 1)) == 0`), or bitmask states."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"XOR all elements for single-unique tasks","detail":"Start with `int acc = 0;` and compute `acc ^= num;`."},{"title":"Use `n & (n - 1)` to drop the lowest 1-bit","detail":"Each loop iteration strips one set bit until `n == 0`."}]$dsa$::jsonb,
  key_takeaways = $dsa$["`x ^ x = 0` and `x ^ 0 = x`.","`n & (n - 1)` clears the lowest set bit (even for negative `int`s)."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Omitting parentheses around bitwise checks: `==` binds tighter than `&`, so write `(n & 1) == 0`.","Using signed shift `>>` instead of unsigned shift `>>>` when shifting negative 32-bit `int` values."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class Solution {\n    public int singleNumber(int[] nums) {\n        int acc = 0;\n        for (int num : nums) {\n            acc ^= num;\n        }\n        return acc;\n    }\n\n    public int countOnes(int n) {\n        int count = 0;\n        while (n != 0) {\n            n &= (n - 1);\n            count++;\n        }\n        return count;\n    }\n}"}$dsa$::jsonb
where slug = 'bit-manipulation';

update public.concepts set
  summary = 'Handle both point updates and range sum/min/max queries in O(log n) time.',
  intuition = 'Plain prefix sums query fast (O(1)) but update slowly (O(n)); Fenwick and Segment Trees store hierarchical partial blocks so both update and query take O(log n).',
  overview = 'A Fenwick Tree (Binary Indexed Tree) maintains 1-indexed prefix sums in O(n) space by jumping via lowest set bit `i & -i`. A Segment Tree splits ranges in half recursively in O(4n) space and supports any associative merge (sum, min, max).',
  why_useful = 'Essential whenever an array undergoes dynamic mutations interleaved with range queries.',
  worked_example = $dsa${"title":"Updating index 1 from 3 -> 5 in [1, 3, 5] and querying sum(0..2)","input":"nums = [1, 3, 5], update(1, 5), sumRange(0, 2)","trace":["Initial sum(0..2) = 9.","delta = 5 - 3 = +2; Fenwick adds +2 at 1-based idx 2 -> idx 4 (if <= n).","sumRange(0, 2) = prefix(3) = bit[3] + bit[2] = 5 + 6 = 11."],"output":"11"}$dsa$::jsonb,
  when_to_use = $dsa$["Array values are updated frequently AND you must query range sums/min/max repeatedly.","Counting inversions or smaller elements after self dynamically."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Keep Fenwick Tree 1-indexed","detail":"Use `int i = index + 1;` so `i & -i` is never stuck at 0."},{"title":"Propagate updates up (`i += i & -i`), queries down (`i -= i & -i`)","detail":"Each loop takes at most `log2(n)` bit jumps."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Both point updates and range queries run in O(log n).","Fenwick Tree is shorter for sums; Segment Tree handles min/max and range updates."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Using 0-based indexing in a Fenwick Tree (`0 & -0 == 0` loops forever)."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"class FenwickTree {\n    private final int n;\n    private final int[] nums;\n    private final int[] bit;\n\n    public FenwickTree(int[] input) {\n        this.n = input.length;\n        this.nums = new int[n];\n        this.bit = new int[n + 1];\n        for (int i = 0; i < n; i++) {\n            update(i, input[i]);\n        }\n    }\n\n    public void update(int index, int val) {\n        int delta = val - nums[index];\n        nums[index] = val;\n        for (int i = index + 1; i <= n; i += i & -i) {\n            bit[i] += delta;\n        }\n    }\n\n    private int prefix(int index) {\n        int total = 0;\n        for (int i = index + 1; i > 0; i -= i & -i) {\n            total += bit[i];\n        }\n        return total;\n    }\n\n    public int sumRange(int left, int right) {\n        return prefix(right) - (left > 0 ? prefix(left - 1) : 0);\n    }\n}"}$dsa$::jsonb
where slug = 'segment-trees-and-fenwick';

update public.concepts set
  summary = 'Connect all vertices at minimum cost (Prim/Kruskal MST) and solve K-stop or negative-edge shortest paths (Bellman-Ford).',
  intuition = 'Minimum Spanning Tree picks the cheapest bridges uniting isolated islands; Bellman-Ford relaxes flight routes wave by wave so a 1-stop round never cheats into 2 stops.',
  overview = 'MST algorithms (Prim with a `PriorityQueue` Min Heap or Kruskal with `Arrays.sort` + Union-Find) connect V nodes using V - 1 minimum-cost edges. Bellman-Ford runs K + 1 relaxation rounds over all edges using `Arrays.copyOf(dist, n)` from the prior round.',
  why_useful = 'Handles network wiring cost minimization and shortest paths with hop limits or negative edge weights where plain Dijkstra fails.',
  worked_example = $dsa${"title":"1-stop flight check from 0 -> 2 via 0->1 ($100), 1->2 ($100), 0->2 ($500)","input":"k = 1 stop, src = 0, dst = 2","trace":["Round 0 (0 stops / 1 edge): dist=[0, 100, 500]","Round 1 (1 stop / 2 edges): relax 1->2 from prior dist[1]=100 -> dist[2] = Math.min(500, 100+100) = 200"],"output":"$200"}$dsa$::jsonb,
  when_to_use = $dsa$["'Connect all points/cities with minimum total cost' -> Prim's or Kruskal's MST.","'Cheapest path within at most K stops' or negative edge weights -> Bellman-Ford."]$dsa$::jsonb,
  walkthrough_steps = $dsa$[{"title":"Copy dist before each Bellman-Ford wave","detail":"Read from `dist` and write into `int[] next = Arrays.copyOf(dist, n);` so each round adds at most 1 edge."},{"title":"Choose Prim vs Kruskal for MST","detail":"Use Prim on dense complete graphs (all 2D point pairs); use Kruskal on sparse edge lists."}]$dsa$::jsonb,
  key_takeaways = $dsa$["Bellman-Ford snapshot prevents chaining multiple hops in one round.","Prim's and Kruskal's build V - 1 edge Minimum Spanning Trees."]$dsa$::jsonb,
  common_pitfalls = $dsa$["Modifying `dist` in-place during Bellman-Ford when restricted to K stops.","Adding edge weights to `Integer.MAX_VALUE` directly (overflows to negative—check `dist[u] != INF` first)."]$dsa$::jsonb,
  code_snippets = $dsa${"java":"import java.util.Arrays;\n\nclass Solution {\n    public int findCheapestPrice(int n, int[][] flights, int src, int dst, int k) {\n        final int INF = Integer.MAX_VALUE / 2;\n        int[] dist = new int[n];\n        Arrays.fill(dist, INF);\n        dist[src] = 0;\n\n        for (int step = 0; step <= k; step++) {\n            int[] next = Arrays.copyOf(dist, n);\n            for (int[] flight : flights) {\n                int u = flight[0], v = flight[1], price = flight[2];\n                if (dist[u] != INF && dist[u] + price < next[v]) {\n                    next[v] = dist[u] + price;\n                }\n            }\n            dist = next;\n        }\n        return dist[dst] == INF ? -1 : dist[dst];\n    }\n}"}$dsa$::jsonb
where slug = 'advanced-graph-algorithms';

-- Update Java-oriented hints on affected LeetCode questions
update public.questions set
  additional_patterns = ARRAY['Binary Search Boundary', 'Lower Bound']::text[],
  why_recommended = 'Introduces lower-bound semantics: returning left when target is not found.',
  beginner_hint = 'When the standard while (left <= right) loop exits without a match, left is the exact sorted insertion index.'
where slug = 'search-insert-position';

update public.questions set
  additional_patterns = ARRAY['Postfix Parsing', 'Integer Truncation']::text[],
  why_recommended = 'Classic stack application for expression evaluation without parentheses ambiguity.',
  beginner_hint = 'Push numbers onto an ArrayDeque; on each operator pop right operand b then left operand a, compute (a op b) using Java integer division (truncates toward zero), and push back.'
where slug = 'evaluate-reverse-polish-notation';

update public.questions set
  additional_patterns = ARRAY['Max-Heap (PriorityQueue)', 'Simulation']::text[],
  why_recommended = 'Cleanly teaches simulating a Max Heap in Java using PriorityQueue with Collections.reverseOrder().',
  beginner_hint = 'Push weights into new PriorityQueue<>(Collections.reverseOrder()), poll two heaviest stones y and x, and offer (y - x) back if unequal.'
where slug = 'last-stone-weight';

update public.questions set
  additional_patterns = ARRAY['Graph BFS / DFS', 'DSU Alternative']::text[],
  why_recommended = 'Simplest warm-up to build an undirected adjacency list and verify path reachability with a visited set.',
  beginner_hint = 'Build List<List<Integer>> graph for both edge directions, then run BFS/DFS from source tracking a boolean[] visited array.'
where slug = 'find-if-path-exists-in-graph';

update public.questions set
  additional_patterns = ARRAY['Loop Ordering Invariant', '1D Tabulation']::text[],
  why_recommended = 'Crucial contrast with Coin Change / Climbing Stairs: putting coins in the outer loop avoids permutation double-counting.',
  beginner_hint = 'Loop `for (int coin : coins)` OUTER, and `for (int a = coin; a <= amount; a++)` INNER summing `dp[a] += dp[a - coin]`.'
where slug = 'coin-change-ii';

update public.questions set
  additional_patterns = ARRAY['XOR Sum + AND Carry', '32-Bit Masking']::text[],
  why_recommended = 'Deconstructs hardware binary addition: XOR gives sum without carry, AND << 1 propagates carry bits.',
  beginner_hint = 'In Java `int` is already 32-bit two''s complement: loop `while (b != 0)`, compute `carry = (a & b) << 1`, `a = a ^ b`, `b = carry`.'
where slug = 'sum-of-two-integers';

commit;

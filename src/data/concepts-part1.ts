import type { CodeSnippets, WalkthroughStep, WorkedExample } from "@/types/database";

export interface SeedConcept {
  stageSlug: string;
  slug: string;
  title: string;
  category: string;
  summary: string;
  intuition: string;
  overview: string;
  whyUseful: string;
  workedExample: WorkedExample;
  whenToUse: string[];
  diagramType: string;
  walkthroughSteps: WalkthroughStep[];
  keyTakeaways: string[];
  commonPitfalls: string[];
  codeSnippets: CodeSnippets;
  timeComplexity: string;
  spaceComplexity: string;
  orderIndex: number;
  readTimeMinutes: number;
}

export const CONCEPTS_PART_1: SeedConcept[] = [
  {
    stageSlug: "fundamentals",
    slug: "big-o-notation",
    title: "Big-O Time & Space Complexity",
    category: "Foundations",
    summary: "Measure how an algorithm's operations and extra memory scale as input size n grows.",
    intuition: "Big-O describes the shape of growth, not stopwatch milliseconds—doubling n doubles O(n) work, barely changes O(log n), and quadruples O(n²).",
    overview:
      "Big-O notation expresses the worst-case upper bound on the number of steps (time) and extra memory (space) an algorithm needs relative to input size n, ignoring constant multipliers.",
    whyUseful:
      "LeetCode constraints like n <= 10⁵ immediately tell you whether an O(n²) nested loop will Time Limit Exceed (TLE) before you waste time coding it.",
    workedExample: {
      title: "Checking if an array contains any duplicate",
      input: "nums = [4, 7, 2, 7]",
      trace: [
        "Start with seen = new HashSet<>() (empty set).",
        "Read 4 -> not in seen -> seen = {4}.",
        "Read 7 -> not in seen -> seen = {4, 7}.",
        "Read 2 -> not in seen -> seen = {4, 7, 2}.",
        "Read 7 -> seen.add(7) returns false -> return true immediately!",
      ],
      output: "true (in 4 steps -> O(n) time, O(n) space)",
    },
    whenToUse: [
      "Always check input size n in the problem constraints before picking an approach.",
      "n <= 10³ allows O(n²); n <= 10⁵ usually needs O(n log n) or O(n); n <= 20 hints at O(2ⁿ) backtracking.",
    ],
    diagramType: "big_o",
    walkthroughSteps: [
      {
        title: "Count dominant loops relative to n",
        detail: "One loop over n items is O(n). A loop nested inside another over n items is O(n²).",
      },
      {
        title: "Drop constants and smaller terms",
        detail: "Two separate O(n) passes (2n) simplify to O(n); O(n² + n) simplifies to O(n²).",
      },
      {
        title: "Count extra memory allocations",
        detail: "New arrays, HashSet/HashMap collections, and recursive call stack depth count toward space complexity.",
      },
    ],
    keyTakeaways: [
      "O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ).",
      "Always inspect constraints first to pick a passing complexity.",
    ],
    commonPitfalls: [
      "Calling `list.contains(x)` or `Arrays.copyOfRange(nums, i, j)` inside a loop without noticing it adds an extra O(n) factor.",
      "Forgetting that recursion uses O(depth) stack memory.",
    ],
    codeSnippets: {
      java: `import java.util.HashSet;
import java.util.Set;

class Solution {
    public boolean hasDuplicate(int[] nums) {
        Set<Integer> seen = new HashSet<>();
        for (int num : nums) {     // Runs at most n times -> O(n)
            if (!seen.add(num)) {  // HashSet add/lookup is O(1) avg
                return true;
            }
        }
        return false;
    }
}`,
    },
    timeComplexity: "O(1) to O(2ⁿ)",
    spaceComplexity: "O(1) to O(n)",
    orderIndex: 1,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "fundamentals",
    slug: "recursion-and-call-stack",
    title: "Recursion Basics & The Call Stack",
    category: "Foundations",
    summary: "Solve problems by delegating smaller versions of the same task until reaching a base case.",
    intuition: "Each recursive call pauses the current method on a stack of sticky notes, solves a smaller subproblem, and resumes when the note below returns.",
    overview:
      "Recursion is a method calling itself on a strictly smaller input until it hits a base case that returns directly without further calls.",
    whyUseful:
      "Trees, backtracking, divide-and-conquer sorting, and graph traversals are naturally nested—recursion expresses them in a few clean lines instead of manual stacks.",
    workedExample: {
      title: "Tracing factorial(3) on the call stack",
      input: "n = 3",
      trace: [
        "factorial(3) waits for 3 * factorial(2)",
        "factorial(2) waits for 2 * factorial(1)",
        "factorial(1) hits base case -> returns 1",
        "factorial(2) resumes -> returns 2 * 1 = 2",
        "factorial(3) resumes -> returns 3 * 2 = 6",
      ],
      output: "6",
    },
    whenToUse: [
      "The problem can be broken into smaller self-similar subproblems (trees, subsets, Fibonacci).",
      "Problem constraints mention nested structures or recursive definitions.",
    ],
    diagramType: "recursion_stack",
    walkthroughSteps: [
      {
        title: "Define the base case first",
        detail: "Decide the simplest input (such as n <= 1 or node == null) that returns an answer directly.",
      },
      {
        title: "Make progress toward the base case",
        detail: "Each call must pass a smaller argument (n - 1, node.left, left + 1) so it eventually terminates.",
      },
      {
        title: "Combine the returned results",
        detail: "Use the subproblem return values to build the current call's answer.",
      },
    ],
    keyTakeaways: [
      "Every active recursive call occupies a frame on the JVM call stack (O(depth) space).",
      "Branching recursion without caching repeats work exponentially (O(2ⁿ)).",
    ],
    commonPitfalls: [
      "Forgetting the base case, causing a StackOverflowError.",
      "Recomputing identical recursive states (e.g., naive fib(n - 1) + fib(n - 2)) instead of memoizing with a HashMap or array.",
    ],
    codeSnippets: {
      java: `import java.util.HashMap;
import java.util.Map;

class Solution {
    public int fib(int n) {
        return fibMemo(n, new HashMap<>());
    }

    private int fibMemo(int n, Map<Integer, Integer> memo) {
        if (n <= 1) {                    // Base case
            return n;
        }
        if (memo.containsKey(n)) {       // Reuse cached subproblem
            return memo.get(n);
        }
        int ans = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
        memo.put(n, ans);
        return ans;
    }
}`,
    },
    timeComplexity: "O(n) memoized / O(2ⁿ) uncached",
    spaceComplexity: "O(n) call stack",
    orderIndex: 2,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "arrays",
    slug: "arrays-and-memory",
    title: "Arrays, Traversal & Prefix Sums",
    category: "Arrays & Strings",
    summary: "Store items contiguously for O(1) indexing and precompute running totals for instant range sums.",
    intuition: "Like numbered lockers side by side: jumping to locker #42 is instant, and subtracting day-4's total from day-10's total gives days 5–10 immediately.",
    overview:
      "An array places elements in adjacent memory slots so reading or writing arr[i] is O(1). A prefix sum array stores cumulative totals up to each index so any subarray sum takes one subtraction.",
    whyUseful:
      "Prefix sums eliminate repeated inner sum loops, turning O(n²) range-sum checks into O(n) single-pass solutions.",
    workedExample: {
      title: "Building a running sum array",
      input: "nums = [2, 5, 1, 3]",
      trace: [
        "i = 0: total = 0 + 2 = 2  -> ans = [2]",
        "i = 1: total = 2 + 5 = 7  -> ans = [2, 7]",
        "i = 2: total = 7 + 1 = 8  -> ans = [2, 7, 8]",
        "i = 3: total = 8 + 3 = 11 -> ans = [2, 7, 8, 11]",
      ],
      output: "[2, 7, 8, 11] (and sum of indices 1..3 is 11 - 2 = 9)",
    },
    whenToUse: [
      "The problem asks for multiple subarray sums or cumulative totals across indices.",
      "You need O(1) positional lookups across sequential data.",
    ],
    diagramType: "arrays_prefix",
    walkthroughSteps: [
      {
        title: "Keep a running total during traversal",
        detail: "Initialize total = 0 and add nums[i] once per step into an int[] of length nums.length.",
      },
      {
        title: "Query any slice [l..r] in O(1)",
        detail: "With prefix[0] = 0 and prefix[i + 1] = prefix[i] + nums[i], sum(l..r) = prefix[r + 1] - prefix[l].",
      },
    ],
    keyTakeaways: [
      "Index access and ArrayList end-add are O(1) amortized; inserting at index 0 is O(n).",
      "Prefix sums trade O(n) setup for O(1) range sums.",
    ],
    commonPitfalls: [
      "Calling `list.remove(0)` or `list.add(0, x)` on an ArrayList inside a loop, shifting all elements in O(n) every step.",
      "Off-by-one bugs when subtracting prefix[l - 1] at l == 0.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int[] runningSum(int[] nums) {
        int[] ans = new int[nums.length];
        int total = 0;
        for (int i = 0; i < nums.length; i++) {
            total += nums[i];
            ans[i] = total;
        }
        return ans;
    }
}`,
    },
    timeComplexity: "O(n) build, O(1) query",
    spaceComplexity: "O(n)",
    orderIndex: 3,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "arrays",
    slug: "two-pointers-pattern",
    title: "Two Pointers Technique",
    category: "Arrays & Strings",
    summary: "Move two indices inward or in tandem to replace nested loops in O(1) extra space.",
    intuition: "Two people at opposite ends of a sorted shelf looking for two books summing to $20 step left when the pair is too pricey or right when it's too cheap.",
    overview:
      "Two Pointers uses two index variables (often left at 0 and right at n - 1) that advance based on a clear comparison rule until they meet.",
    whyUseful:
      "Turns O(n²) pair searches on sorted arrays and palindrome checks into O(n) time while using O(1) extra memory.",
    workedExample: {
      title: "Sorted Two Sum for target = 9",
      input: "numbers = [1, 2, 4, 7, 11], target = 9",
      trace: [
        "L=0 (1), R=4 (11): sum = 12 > 9 -> move R left to 3",
        "L=0 (1), R=3 (7):  sum = 8  < 9 -> move L right to 1",
        "L=1 (2), R=3 (7):  sum = 9 == 9 -> found [2, 4] (1-indexed)",
      ],
      output: "[2, 4]",
    },
    whenToUse: [
      "Input array is sorted (or Arrays.sort is allowed) and you need pairs/triplets matching a target.",
      "Checking palindromes, merging two sorted arrays, or maximizing container area between two boundaries.",
    ],
    diagramType: "two_pointers",
    walkthroughSteps: [
      {
        title: "Place pointers at starting boundaries",
        detail: "Set int left = 0, right = numbers.length - 1; for converging scans.",
      },
      {
        title: "Decide which pointer moves",
        detail: "Compare the pair against the goal and move the pointer that strictly eliminates impossible candidates.",
      },
      {
        title: "Skip duplicates if unique combinations are required",
        detail: "After finding a valid 3Sum triplet, advance past equal consecutive values.",
      },
    ],
    keyTakeaways: [
      "Runs in O(n) time and O(1) extra space on sorted/symmetric inputs.",
      "Always prove why moving one pointer cannot skip a valid answer.",
    ],
    commonPitfalls: [
      "Using while (left <= right) when two distinct indices are required (use left < right).",
      "Forgetting to skip consecutive duplicates in 3Sum.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int[] twoSumSorted(int[] numbers, int target) {
        int left = 0;
        int right = numbers.length - 1;
        while (left < right) {
            int curr = numbers[left] + numbers[right];
            if (curr == target) {
                return new int[] { left + 1, right + 1 };
            }
            if (curr < target) {
                left++;
            } else {
                right--;
            }
        }
        return new int[0];
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(1)",
    orderIndex: 4,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "arrays",
    slug: "sliding-window-pattern",
    title: "Sliding Window Pattern",
    category: "Arrays & Strings",
    summary: "Maintain a valid contiguous window [left..right] incrementally in O(n) total time.",
    intuition: "Like looking through a train window: as you slide forward, subtract the car leaving the back and add the car entering the front instead of recounting everything.",
    overview:
      "Sliding Window tracks a contiguous slice [left, right]. Expanding right adds a new item; whenever the window breaks a rule (or satisfies a minimum goal), advancing left restores validity.",
    whyUseful:
      "Every element enters via right once and leaves via left at most once, turning brute-force O(n²) subarray scans into O(n).",
    workedExample: {
      title: "Longest substring without repeating characters",
      input: 's = "abca"',
      trace: [
        "right=0 ('a'): window={'a'}, best=1",
        "right=1 ('b'): window={'a','b'}, best=2",
        "right=2 ('c'): window={'a','b','c'}, best=3",
        "right=3 ('a'): duplicate! remove s.charAt(0)='a', left=1 -> add 'a' -> len=3",
      ],
      output: "3",
    },
    whenToUse: [
      "The problem asks for the longest, shortest, or count of contiguous subarrays or substrings.",
      "Adding elements grows a monotonic quantity (or breaks uniqueness/k-replacements) and shrinking left restores it.",
    ],
    diagramType: "sliding_window",
    walkthroughSteps: [
      {
        title: "Expand right boundary",
        detail: "Add nums[right] or s.charAt(right) into your window state (HashSet, sum, or frequency HashMap).",
      },
      {
        title: "Shrink left while invalid",
        detail: "While the window constraint is violated, remove s.charAt(left) from state and increment left.",
      },
      {
        title: "Update best answer",
        detail: "Compute current window length with right - left + 1.",
      },
    ],
    keyTakeaways: [
      "Window length is always right - left + 1.",
      "Only works on contiguous subarrays/substrings.",
    ],
    commonPitfalls: [
      "Forgetting to remove s.charAt(left) from the window HashMap/HashSet before incrementing left.",
      "Applying positive-only sum sliding window when negative numbers exist.",
    ],
    codeSnippets: {
      java: `import java.util.HashSet;
import java.util.Set;

class Solution {
    public int lengthOfLongestSubstring(String s) {
        Set<Character> window = new HashSet<>();
        int left = 0;
        int best = 0;
        for (int right = 0; right < s.length(); right++) {
            char ch = s.charAt(right);
            while (window.contains(ch)) {
                window.remove(s.charAt(left));
                left++;
            }
            window.add(ch);
            best = Math.max(best, right - left + 1);
        }
        return best;
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(k) window state",
    orderIndex: 5,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "strings",
    slug: "strings-patterns",
    title: "Strings: Frequency Counting, Palindromes & Anagrams",
    category: "Arrays & Strings",
    summary: "Compare anagrams by character counts, check palindromes in O(1) space, and build strings with StringBuilder.",
    intuition: "Two words are anagrams if dumping their letter tiles onto a table leaves identical piles for 'a' through 'z'.",
    overview:
      "Strings in Java are immutable objects. Counting frequencies with an `int[26]` array (or `HashMap<Character, Integer>`) and scanning inward with two pointers solves anagram, palindrome, and substring matching problems cleanly.",
    whyUseful:
      "Frequency counting drops anagram checks from O(n log n) sorting to O(n) time and O(1) fixed-alphabet space.",
    workedExample: {
      title: "Checking if 'rat' and 'tar' are anagrams",
      input: 's = "rat", t = "tar"',
      trace: [
        "Length check: 3 == 3 -> continue.",
        "Process pairs: (+r, -t), (+a, -a), (+t, -r).",
        "All counts cancel out to 0 -> true!",
      ],
      output: "true",
    },
    whenToUse: [
      "Problems mention anagrams, character permutations, palindromes, or letter frequencies.",
      "Alphabet is restricted (e.g., lowercase English letters a–z).",
    ],
    diagramType: "strings_freq",
    walkthroughSteps: [
      {
        title: "Verify matching lengths early",
        detail: "Two strings of different lengths can never be anagrams.",
      },
      {
        title: "Count frequencies in an int[26] array or HashMap",
        detail: "Increment for s.charAt(i) - 'a', decrement for t.charAt(i) - 'a', or serialize counts with StringBuilder as a HashMap key to group anagrams.",
      },
    ],
    keyTakeaways: [
      "Strings are immutable in Java—build results with `StringBuilder` and call `toString()` once.",
      "Compare string contents with `.equals()`, never `==`.",
    ],
    commonPitfalls: [
      "Repeatedly concatenating `res += ch` inside a loop (O(n²) copying instead of O(n) `StringBuilder.append`).",
      "Using `==` to compare two `String` objects instead of `.equals()`.",
    ],
    codeSnippets: {
      java: `class Solution {
    public boolean isAnagram(String s, String t) {
        if (s.length() != t.length()) {
            return false;
        }
        int[] counts = new int[26];
        for (int i = 0; i < s.length(); i++) {
            counts[s.charAt(i) - 'a']++;
            counts[t.charAt(i) - 'a']--;
        }
        for (int count : counts) {
            if (count != 0) {
                return false;
            }
        }
        return true;
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(1) alphabet",
    orderIndex: 6,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "hashing",
    slug: "hash-maps-and-sets",
    title: "Hash Maps, Hash Sets & Frequency Maps",
    category: "Hashing & Sorting",
    summary: "Achieve O(1) average lookups for membership checks, complements, and frequency buckets.",
    intuition: "Instead of searching every seat in a theater for someone who matches your ticket, ask the check-in desk directly if seat (target - yourValue) already arrived.",
    overview:
      "A `HashSet` stores unique items for instant membership testing, while a `HashMap` stores key -> value pairs (indices, counts, or grouped lists) in average O(1) time.",
    whyUseful:
      "Eliminates inner linear scans—turning O(n²) pair lookups and frequency counts into fast O(n) single passes.",
    workedExample: {
      title: "Two Sum complement lookup",
      input: "nums = [2, 7, 11], target = 9",
      trace: [
        "i=0 (2): need 9 - 2 = 7. Not in seen -> seen = {2: 0}.",
        "i=1 (7): need 9 - 7 = 2. Found in seen at index 0! Return [0, 1].",
      ],
      output: "[0, 1]",
    },
    whenToUse: [
      "Problem asks for duplicates, two numbers summing to target, frequency counts, or O(n) grouping.",
      "Array is unsorted and you can afford O(n) extra memory.",
    ],
    diagramType: "hash_map",
    walkthroughSteps: [
      {
        title: "Choose HashSet vs HashMap",
        detail: "Use `HashSet<T>` when you only need presence; use `HashMap<K, V>` when you need indices or counts (with `getOrDefault` / `computeIfAbsent`).",
      },
      {
        title: "Check complement before inserting",
        detail: "In Two Sum, look up `target - nums[i]` before calling `seen.put(nums[i], i)` so an element never pairs with itself.",
      },
    ],
    keyTakeaways: [
      "Average O(1) lookup, insertion, and deletion with `HashMap` and `HashSet`.",
      "Use `String`, boxed primitives, or `List<Integer>` as map keys—never raw arrays like `int[]`.",
    ],
    commonPitfalls: [
      "Inserting `nums[i]` into the map before checking `target - nums[i]`.",
      "Using an `int[]` directly as a `HashMap` key (Java arrays compare object identity, not contents!).",
    ],
    codeSnippets: {
      java: `import java.util.HashMap;
import java.util.Map;

class Solution {
    public int[] twoSum(int[] nums, int target) {
        Map<Integer, Integer> seen = new HashMap<>();
        for (int i = 0; i < nums.length; i++) {
            int needed = target - nums[i];
            if (seen.containsKey(needed)) {
                return new int[] { seen.get(needed), i };
            }
            seen.put(nums[i], i);
        }
        return new int[0];
    }
}`,
    },
    timeComplexity: "O(1) avg lookup, O(n) pass",
    spaceComplexity: "O(n)",
    orderIndex: 7,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "sorting",
    slug: "sorting-algorithms",
    title: "Merge Sort & Sorting Foundations",
    category: "Hashing & Sorting",
    summary: "Understand stable divide-and-conquer sorting with guaranteed O(n log n) performance.",
    intuition: "Merge Sort splits a messy deck down to 1-card piles and zips already-sorted halves together without ever losing order of equal cards.",
    overview:
      "Sorting arranges elements in order so duplicates sit next to each other, two pointers apply, and binary search works. Merge Sort recursively splits the array in half and merges sorted subarrays in guaranteed O(n log n) time using O(n) merge memory. Java's `Arrays.sort` uses TimSort (stable, Merge-based) for objects and Dual-Pivot Quicksort for primitives.",
    whyUseful:
      "Reliable worst-case O(n log n) runtime handles adversarial sorted inputs, and the merge step itself unlocks counting inversions and merging sorted lists.",
    workedExample: {
      title: "Merge Sort trace on [5, 2, 3, 1]",
      input: "[5, 2, 3, 1]",
      trace: [
        "Split into [5, 2] and [3, 1]",
        "Split into [5], [2] -> merge -> [2, 5]",
        "Split into [3], [1] -> merge -> [1, 3]",
        "Merge [2, 5] and [1, 3] with two pointers -> [1, 2, 3, 5]",
      ],
      output: "[1, 2, 3, 5]",
    },
    whenToUse: [
      "Worst-case O(n log n) is required and O(n) auxiliary space is allowed.",
      "Stability matters (equal keys must preserve their original relative order) or you are merging sorted streams/lists.",
    ],
    diagramType: "sorting_merge",
    walkthroughSteps: [
      {
        title: "Divide array in half recursively",
        detail: "Base case: array of length <= 1 is already sorted.",
      },
      {
        title: "Merge two sorted halves",
        detail: "Compare left[i] <= right[j] (using <= preserves stability) and copy the smaller value first.",
      },
    ],
    keyTakeaways: [
      "Merge Sort is stable and guaranteed O(n log n) worst-case.",
      "Use `Integer.compare(a, b)` inside Java comparators instead of `a - b` to prevent overflow.",
    ],
    commonPitfalls: [
      "Writing `<` instead of `<=` during merge breaks stability.",
      "Writing `(a, b) -> a[0] - b[0]` in `Arrays.sort` when negative values can cause integer overflow.",
    ],
    codeSnippets: {
      java: `import java.util.Arrays;

class Solution {
    public int[] mergeSort(int[] nums) {
        if (nums.length <= 1) {
            return nums;
        }
        int mid = nums.length / 2;
        int[] left = mergeSort(Arrays.copyOfRange(nums, 0, mid));
        int[] right = mergeSort(Arrays.copyOfRange(nums, mid, nums.length));
        return merge(left, right);
    }

    private int[] merge(int[] left, int[] right) {
        int[] merged = new int[left.length + right.length];
        int i = 0, j = 0, k = 0;
        while (i < left.length && j < right.length) {
            if (left[i] <= right[j]) {
                merged[k++] = left[i++];
            } else {
                merged[k++] = right[j++];
            }
        }
        while (i < left.length) merged[k++] = left[i++];
        while (j < right.length) merged[k++] = right[j++];
        return merged;
    }
}`,
    },
    timeComplexity: "O(n log n) always",
    spaceComplexity: "O(n)",
    orderIndex: 8,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "sorting",
    slug: "quicksort-and-basic-sorts",
    title: "Basic Sorts & Quicksort Partitioning",
    category: "Hashing & Sorting",
    summary: "Compare O(n²) elementary sorts (Bubble, Selection, Insertion) with in-place Quicksort partitioning.",
    intuition: "Insertion Sort slides each new playing card left into place; Quicksort picks a pivot card, puts smaller cards left and bigger right, and sorts each side in place.",
    overview:
      "Basic O(n²) sorts teach core invariants: Bubble swaps adjacent inversions, Selection picks the minimum per pass, and Insertion shifts elements right (running in O(n) on nearly sorted data!). Quicksort partitions around a pivot in O(n) so the pivot lands at its final index, averaging O(n log n) time in O(log n) stack space.",
    whyUseful:
      "Partitioning is the engine behind Dutch National Flag 3-way sorting (Sort Colors), Quickselect (O(n) average Kth largest), and custom comparator problems.",
    workedExample: {
      title: "Lomuto partition on [4, 7, 2, 5, 3] with pivot = 3",
      input: "nums = [4, 7, 2, 5, 3], pivot = nums[4] = 3",
      trace: [
        "store = 0; j=0 (4 > 3) skip; j=1 (7 > 3) skip",
        "j=2 (2 <= 3): swap nums[2] and nums[0] -> [2, 7, 4, 5, 3], store = 1",
        "j=3 (5 > 3) skip",
        "Final pivot swap nums[1] and nums[4] -> [2, 3, 4, 5, 7], pivot index = 1",
      ],
      output: "pivot index 1 ([2] | 3 | [4, 5, 7])",
    },
    whenToUse: [
      "In-place sorting with O(log n) extra stack space (Quicksort) or very small / nearly sorted arrays (Insertion Sort).",
      "Value-bucket counting or 3-way partitioning (0s, 1s, 2s) when only a few distinct values exist.",
    ],
    diagramType: "sorting_merge",
    walkthroughSteps: [
      {
        title: "Choose a balanced pivot before partitioning",
        detail: "Swap a middle or random index to `high` so already-sorted inputs don't degrade Quicksort to O(n²).",
      },
      {
        title: "Sweep store boundary across [low..high - 1]",
        detail: "Whenever `nums[j] <= pivot`, swap with `nums[store]` and increment `store`; finish by swapping pivot into `store`.",
      },
      {
        title: "Recurse on both sides excluding pivot",
        detail: "Sort `[low, p - 1]` and `[p + 1, high]` independently.",
      },
    ],
    keyTakeaways: [
      "Insertion Sort is stable and O(n) best-case on nearly sorted arrays; Bubble and Selection are mainly educational.",
      "Quicksort averages O(n log n) in-place, but worst-case is O(n²) without a good/random pivot.",
    ],
    commonPitfalls: [
      "Picking `nums[high]` unconditionally without randomizing or using the midpoint, causing TLE on sorted arrays.",
      "Recursing on `[low, p]` instead of `[low, p - 1]` in Lomuto partition, causing infinite recursion.",
    ],
    codeSnippets: {
      java: `class Solution {
    public void insertionSort(int[] nums) {
        for (int i = 1; i < nums.length; i++) {
            int key = nums[i];
            int j = i - 1;
            while (j >= 0 && nums[j] > key) {
                nums[j + 1] = nums[j];
                j--;
            }
            nums[j + 1] = key;
        }
    }

    public void quickSort(int[] nums, int low, int high) {
        if (low >= high) {
            return;
        }
        int mid = low + (high - low) / 2;
        swap(nums, mid, high); // Move midpoint pivot to end to avoid sorted O(n^2)
        int pivotIdx = partition(nums, low, high);
        quickSort(nums, low, pivotIdx - 1);
        quickSort(nums, pivotIdx + 1, high);
    }

    private int partition(int[] nums, int low, int high) {
        int pivot = nums[high];
        int store = low;
        for (int j = low; j < high; j++) {
            if (nums[j] <= pivot) {
                swap(nums, store, j);
                store++;
            }
        }
        swap(nums, store, high);
        return store;
    }

    private void swap(int[] nums, int i, int j) {
        int tmp = nums[i];
        nums[i] = nums[j];
        nums[j] = tmp;
    }
}`,
    },
    timeComplexity: "O(n²) basic / O(n log n) avg Quick",
    spaceComplexity: "O(1) basic / O(log n) Quick stack",
    orderIndex: 9,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "binary-search",
    slug: "binary-search-pattern",
    title: "Binary Search & Rotated Arrays",
    category: "Search & Linked Lists",
    summary: "Cut sorted and rotated-sorted arrays in half repeatedly to find targets in O(log n).",
    intuition: "Opening a dictionary straight to the middle lets you throw away half the pages in a single glance.",
    overview:
      "Binary Search narrows an inclusive interval [left, right] by comparing the midpoint against a target. On a rotated sorted array, at least one half ([left..mid] or [mid..right]) is still strictly sorted—identify it first, then check whether target lies inside that sorted range.",
    whyUseful:
      "Searches 1,000,000 sorted elements in ~20 comparisons and extends cleanly to flattened sorted 2D matrices.",
    workedExample: {
      title: "Finding target = 7 in a sorted array",
      input: "nums = [1, 3, 5, 7, 9], target = 7",
      trace: [
        "left=0, right=4 -> mid=2 (nums[2]=5 < 7) -> left = 3",
        "left=3, right=4 -> mid=3 (nums[3]=7 == 7) -> return 3",
      ],
      output: "Index 3",
    },
    whenToUse: [
      "Input array or matrix is sorted (or rotated-sorted) and O(log n) time is required.",
      "Looking up an exact target value or pivot minimum.",
    ],
    diagramType: "binary_search",
    walkthroughSteps: [
      {
        title: "Maintain strict inclusive bounds [left, right]",
        detail: "Loop while (left <= right) and compute int mid = left + (right - left) / 2; to avoid 32-bit int overflow.",
      },
      {
        title: "Discard the half that cannot contain target",
        detail: "Set left = mid + 1 or right = mid - 1 so the search range always shrinks strictly.",
      },
    ],
    keyTakeaways: [
      "Always compute `mid = left + (right - left) / 2` in Java—`(left + right) / 2` can overflow `int`.",
      "In rotated sorted arrays, one side of `mid` is always sorted.",
    ],
    commonPitfalls: [
      "Writing `left = mid` or `right = mid` under `while (left <= right)`, causing an infinite loop.",
      "Using `<` instead of `<=` when comparing `nums[left] <= nums[mid]` in rotated arrays.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int binarySearch(int[] nums, int target) {
        int left = 0;
        int right = nums.length - 1;
        while (left <= right) {
            int mid = left + (right - left) / 2;
            if (nums[mid] == target) {
                return mid;
            }
            if (nums[mid] < target) {
                left = mid + 1;
            } else {
                right = mid - 1;
            }
        }
        return -1;
    }
}`,
    },
    timeComplexity: "O(log n)",
    spaceComplexity: "O(1)",
    orderIndex: 10,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "binary-search",
    slug: "binary-search-on-answers",
    title: "Binary Search Boundaries & Search on Answers",
    category: "Search & Linked Lists",
    summary: "Find first/last duplicate boundaries and minimize valid speeds or capacities over monotonic predicates.",
    intuition: "If you can eat all bananas at speed 6, you can also eat them at 7, 8, 9... Turn the question into a yes/no wall (false, false, true, true) and binary search the first 'true'.",
    overview:
      "Boundary search replaces exact equality with `lowerBound`—finding the smallest index where a condition holds (duplicates, insertion position, first bad version). Binary Search on Answers applies the same template to a numeric answer range `[low, high]` using a linear `canFinish(mid)` helper.",
    whyUseful:
      "Turns optimization problems ('minimum possible speed, days, or max load') into simple feasibility checks in O(n log R) time.",
    workedExample: {
      title: "Koko Eating Bananas: piles = [3, 6, 7, 11], h = 8 hours",
      input: "piles = [3, 6, 7, 11], h = 8 (search speed k in [1..11])",
      trace: [
        "mid = 6: hours = ceil(3/6)+ceil(6/6)+ceil(7/6)+ceil(11/6) = 1+1+2+2 = 6 <= 8 -> feasible! right = 6",
        "mid = 3: hours = 1+2+3+4 = 10 > 8 -> too slow! left = 4",
        "mid = 5: hours = 1+2+2+3 = 8 <= 8 -> feasible! right = 5",
        "mid = 4: hours = 1+2+2+3 = 8 <= 8 -> feasible! right = 4 (left == right)",
      ],
      output: "Minimum speed k = 4",
    },
    whenToUse: [
      "Duplicates exist and you need the leftmost (first >= target) or rightmost occurrence.",
      "Problem asks for 'minimum speed/capacity/days' or 'minimize the maximum' with a monotonic feasibility rule.",
    ],
    diagramType: "binary_search",
    walkthroughSteps: [
      {
        title: "Use half-open convergence while (left < right)",
        detail: "When `feasible(mid)` is true, keep `mid` via `right = mid`; when false, discard via `left = mid + 1`.",
      },
      {
        title: "Pick safe inclusive answer bounds",
        detail: "For speed/capacity, `left = 1` (never 0 when dividing!) and `right = maxPile`. Accumulate totals in a `long`.",
      },
    ],
    keyTakeaways: [
      "`while (left < right)` with `right = mid` and `left = mid + 1` cleanly converges on the first true index.",
      "Ceiling division for positive integers in Java is `(pile + speed - 1) / speed`.",
    ],
    commonPitfalls: [
      "Setting `left = 0` when `mid` is used as a divisor (causes `ArithmeticException: / by zero`).",
      "Summing hours or weights into `int` instead of `long`, risking overflow on large inputs.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int lowerBound(int[] nums, int target) {
        int left = 0;
        int right = nums.length;
        while (left < right) {
            int mid = left + (right - left) / 2;
            if (nums[mid] >= target) {
                right = mid;
            } else {
                left = mid + 1;
            }
        }
        return left;
    }

    public int minEatingSpeed(int[] piles, int h) {
        int left = 1;
        int right = 1;
        for (int pile : piles) {
            right = Math.max(right, pile);
        }
        while (left < right) {
            int mid = left + (right - left) / 2;
            if (canFinish(piles, h, mid)) {
                right = mid;
            } else {
                left = mid + 1;
            }
        }
        return left;
    }

    private boolean canFinish(int[] piles, int h, int speed) {
        long hours = 0;
        for (int pile : piles) {
            hours += (pile + speed - 1L) / speed;
        }
        return hours <= h;
    }
}`,
    },
    timeComplexity: "O(log n) bound / O(n log R) answer",
    spaceComplexity: "O(1)",
    orderIndex: 11,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "linked-lists",
    slug: "linked-lists-fast-slow",
    title: "Singly Linked Lists & Reversal",
    category: "Search & Linked Lists",
    summary: "Traverse node chains safely and reverse pointers in-place with O(1) extra memory.",
    intuition: "Think of a scavenger hunt where each clue holds the next address—save the old address before changing where the clue points.",
    overview:
      "A singly linked list connects `ListNode` objects via `.next` references rather than contiguous memory. Reversing a list iteratively keeps three references (`prev`, `curr`, `nxt`) to flip each arrow backward in a single O(n) pass.",
    whyUseful:
      "In-place reversal is the foundational mutation primitive used by Palindrome Linked List, Reorder List, and Reverse Nodes in k-Group.",
    workedExample: {
      title: "Reversing 1 -> 2 -> 3 -> null",
      input: "head = 1 -> 2 -> 3 -> null",
      trace: [
        "prev=null, curr=1: save nxt=2, set 1.next=null, prev=1, curr=2",
        "prev=1, curr=2: save nxt=3, set 2.next=1, prev=2, curr=3",
        "prev=2, curr=3: save nxt=null, set 3.next=2, prev=3, curr=null",
      ],
      output: "3 -> 2 -> 1 -> null",
    },
    whenToUse: [
      "Input is a ListNode chain requiring reversal, duplicate skipping, or Nth-from-end rewiring.",
      "Constraints ask for O(1) extra space on linked structures.",
    ],
    diagramType: "linked_list",
    walkthroughSteps: [
      {
        title: "Save nxt = curr.next before rewiring",
        detail: "Never overwrite curr.next until nxt holds the remaining list.",
      },
      {
        title: "Advance prev then curr",
        detail: "After `curr.next = prev;`, slide `prev = curr;` and `curr = nxt;` until `curr == null`.",
      },
    ],
    keyTakeaways: [
      "At loop exit (`curr == null`), `prev` points to the new head.",
      "Iterative reversal uses O(1) space; recursive reversal uses O(n) stack space.",
    ],
    commonPitfalls: [
      "Losing the tail of the list by forgetting `ListNode nxt = curr.next;`.",
      "Returning `head` (now the tail!) instead of `prev`.",
    ],
    codeSnippets: {
      java: `class ListNode {
    int val;
    ListNode next;
    ListNode(int val) { this.val = val; }
}

class Solution {
    public ListNode reverseList(ListNode head) {
        ListNode prev = null;
        ListNode curr = head;
        while (curr != null) {
            ListNode nxt = curr.next;
            curr.next = prev;
            prev = curr;
            curr = nxt;
        }
        return prev;
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(1)",
    orderIndex: 12,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "linked-lists",
    slug: "linked-list-merging-and-cycles",
    title: "Fast/Slow Pointers & Merging Lists",
    category: "Search & Linked Lists",
    summary: "Find midpoints, detect cycles with Floyd's Tortoise & Hare, and merge sorted lists with dummy sentinels.",
    intuition: "Two runners on a circular track where one moves twice as fast must eventually lap the other; a dummy starting node lets you stitch two sorted queues without checking which goes first.",
    overview:
      "Fast/Slow pointers advance `slow` by 1 node and `fast` by 2 nodes per iteration. When `fast` hits `null`, `slow` stands at the midpoint; if `slow == fast`, there is a cycle (resetting one pointer to `head` and stepping both by 1 meets at the cycle entry). A dummy sentinel node `new ListNode(0)` removes empty-head branches while merging sorted chains.",
    whyUseful:
      "Solves midpoint splitting, palindrome verification, cycle detection, and K-way merging in O(1) extra space.",
    workedExample: {
      title: "Merging 1 -> 4 and 2 -> 3 using a dummy head",
      input: "l1 = 1 -> 4, l2 = 2 -> 3",
      trace: [
        "dummy(0), tail = dummy. Compare 1 vs 2 -> attach 1, l1=4, tail=1",
        "Compare 4 vs 2 -> attach 2, l2=3, tail=2",
        "Compare 4 vs 3 -> attach 3, l2=null, tail=3",
        "l2 exhausted -> attach remaining l1 (4) -> return dummy.next",
      ],
      output: "1 -> 2 -> 3 -> 4",
    },
    whenToUse: [
      "Finding the middle of a list, checking/locating a cycle, or splitting a list to reorder/palindrome-check.",
      "Stitching two sorted linked lists together without allocating new nodes.",
    ],
    diagramType: "linked_list",
    walkthroughSteps: [
      {
        title: "Guard both fast and fast.next",
        detail: "Always loop `while (fast != null && fast.next != null)` so `fast.next.next` never throws NullPointerException.",
      },
      {
        title: "Use dummy sentinel and attach leftover tail",
        detail: "Return `dummy.next` after linking `tail.next = (l1 != null) ? l1 : l2;`.",
      },
    ],
    keyTakeaways: [
      "Floyd's algorithm detects cycles in O(n) time and O(1) memory (no HashSet needed).",
      "Dummy sentinels remove special-case code for the very first inserted node.",
    ],
    commonPitfalls: [
      "Checking `slow.val == fast.val` instead of reference equality `slow == fast` when detecting cycles.",
      "Forgetting to sever `prev.next = null` before reversing the second half of a split list.",
    ],
    codeSnippets: {
      java: `class ListNode {
    int val;
    ListNode next;
    ListNode(int val) { this.val = val; }
}

class Solution {
    public boolean hasCycle(ListNode head) {
        ListNode slow = head;
        ListNode fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;
            fast = fast.next.next;
            if (slow == fast) {
                return true;
            }
        }
        return false;
    }

    public ListNode mergeTwoLists(ListNode l1, ListNode l2) {
        ListNode dummy = new ListNode(0);
        ListNode tail = dummy;
        while (l1 != null && l2 != null) {
            if (l1.val <= l2.val) {
                tail.next = l1;
                l1 = l1.next;
            } else {
                tail.next = l2;
                l2 = l2.next;
            }
            tail = tail.next;
        }
        tail.next = (l1 != null) ? l1 : l2;
        return dummy.next;
    }
}`,
    },
    timeComplexity: "O(n) / O(n + m)",
    spaceComplexity: "O(1)",
    orderIndex: 13,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "stacks",
    slug: "stacks-and-monotonic-stack",
    title: "Stacks, Parentheses & Monotonic Stacks",
    category: "Stacks & Queues",
    summary: "Process nested brackets in LIFO order and resolve next-greater queries in O(n) with ArrayDeque.",
    intuition: "A stack of plates pops the newest plate first; a monotonic stack pops smaller plates underneath whenever a bigger plate arrives.",
    overview:
      "A Stack follows Last-In, First-Out (LIFO). In Java, prefer `Deque<Integer> stack = new ArrayDeque<>()` over the legacy synchronized `Stack` class. Beyond matching parentheses, a Monotonic Stack keeps waiting indices in sorted order—resolving next-greater queries in O(n) total time.",
    whyUseful:
      "Replaces O(n²) 'look ahead for the next warmer/larger bar' scans with a single linear pass.",
    workedExample: {
      title: "Daily Temperatures on [73, 74, 71, 75]",
      input: "temps = [73, 74, 71, 75]",
      trace: [
        "i=0 (73): push 0 -> stack=[0]",
        "i=1 (74): 74 > 73 -> pop 0, ans[0]=1-0=1 -> push 1 -> stack=[1]",
        "i=2 (71): 71 <= 74 -> push 2 -> stack=[1, 2]",
        "i=3 (75): pops 2 (ans[2]=1), pops 1 (ans[1]=2) -> push 3",
      ],
      output: "[1, 2, 1, 0]",
    },
    whenToUse: [
      "Matching nested brackets, parsing expressions, or tracking undo history.",
      "Finding the 'next greater', 'next warmer', or 'previous smaller' element.",
    ],
    diagramType: "stack_lifo",
    walkthroughSteps: [
      {
        title: "Store indices rather than values in Monotonic Stack",
        detail: "Indices let you look up temps[idx] AND compute index distance i - idx.",
      },
      {
        title: "Pop while current breaks monotonic order",
        detail: "Each index enters and leaves the stack at most once -> O(n) total.",
      },
    ],
    keyTakeaways: [
      "Use `ArrayDeque` for fast, unsynchronized O(1) `push`/`pop`/`peek`.",
      "In Valid Parentheses, always finish with `return stack.isEmpty();`.",
    ],
    commonPitfalls: [
      "Calling `stack.peek()` or `stack.pop()` without checking `!stack.isEmpty()` first (throws `NoSuchElementException`).",
      "Using legacy `java.util.Stack` when `ArrayDeque` is faster and recommended.",
    ],
    codeSnippets: {
      java: `import java.util.ArrayDeque;
import java.util.Deque;

class Solution {
    public int[] dailyTemperatures(int[] temps) {
        int[] ans = new int[temps.length];
        Deque<Integer> stack = new ArrayDeque<>(); // Indices waiting for warmer day
        for (int i = 0; i < temps.length; i++) {
            while (!stack.isEmpty() && temps[i] > temps[stack.peek()]) {
                int prev = stack.pop();
                ans[prev] = i - prev;
            }
            stack.push(i);
        }
        return ans;
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(n)",
    orderIndex: 14,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "queues",
    slug: "queues-and-monotonic-deque",
    title: "Queues, Deques & Monotonic Queues",
    category: "Stacks & Queues",
    summary: "Manage FIFO event windows and track sliding-window maximums in O(n) using Java ArrayDeque.",
    intuition: "Like a line at a ticket window—front leaves first. A Monotonic Deque also kicks out weaker older candidates from the back when a stronger newcomer enters.",
    overview:
      "A Queue enforces First-In, First-Out (FIFO). Java's `ArrayDeque` supports O(1) `offerLast`/`pollFirst`/`pollLast` at both ends. A Monotonic Decreasing Deque keeps sliding-window candidate indices sorted so `dq.peekFirst()` is always the current window's maximum.",
    whyUseful:
      "Powers Breadth-First Search, sliding rate limiters, and solves Sliding Window Maximum in O(n) instead of O(n · k).",
    workedExample: {
      title: "Sliding Window Maximum (k = 3) on [1, 3, -1, -3, 5]",
      input: "nums = [1, 3, -1, -3, 5], k = 3",
      trace: [
        "i=0 (1): dq=[0]",
        "i=1 (3): 3>=1 poll 0, dq=[1]",
        "i=2 (-1): dq=[1, 2] -> window [1,3,-1] max=nums[1]=3",
        "i=3 (-3): dq=[1, 2, 3] -> window [3,-1,-3] max=nums[1]=3",
        "i=4 (5): pollFirst expired 1, pollLast 3,2 (<5), dq=[4] -> max=nums[4]=5",
      ],
      output: "[3, 3, 5]",
    },
    whenToUse: [
      "Level-by-level traversal (BFS) or expiring time-window streams (last 3000ms).",
      "Need the maximum or minimum of every fixed-size sliding window in O(n).",
    ],
    diagramType: "queue_deque",
    walkthroughSteps: [
      {
        title: "Expire out-of-window index from the front",
        detail: "If `!dq.isEmpty() && dq.peekFirst() <= i - k`, call `dq.pollFirst()`.",
      },
      {
        title: "Maintain descending order from the back",
        detail: "Call `dq.pollLast()` while `nums[dq.peekLast()] <= nums[i]`, then `dq.offerLast(i)`.",
      },
    ],
    keyTakeaways: [
      "Use `ArrayDeque` for O(1) `pollFirst()`—never `ArrayList.remove(0)`.",
      "Store indices in monotonic deques so window expiration is exact.",
    ],
    commonPitfalls: [
      "Calling `ArrayList.remove(0)` (O(n) shift per step) instead of `ArrayDeque.pollFirst()`.",
      "Recording outputs before `i >= k - 1` when the first window isn't full yet.",
    ],
    codeSnippets: {
      java: `import java.util.ArrayDeque;
import java.util.Deque;

class Solution {
    public int[] maxSlidingWindow(int[] nums, int k) {
        Deque<Integer> dq = new ArrayDeque<>();
        int[] res = new int[nums.length - k + 1];
        for (int i = 0; i < nums.length; i++) {
            if (!dq.isEmpty() && dq.peekFirst() <= i - k) {
                dq.pollFirst();
            }
            while (!dq.isEmpty() && nums[dq.peekLast()] <= nums[i]) {
                dq.pollLast();
            }
            dq.offerLast(i);
            if (i >= k - 1) {
                res[i - k + 1] = nums[dq.peekFirst()];
            }
        }
        return res;
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(k)",
    orderIndex: 15,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "recursion-backtracking",
    slug: "backtracking-decision-trees",
    title: "Backtracking: Subsets & Decision Trees",
    category: "Trees & Heaps",
    summary: "Explore all valid subsets systematically using the Choose -> Explore -> Unchoose template.",
    intuition: "Walk a maze with chalk: step down a branch (Choose), explore it (Explore), and erase your step back to the junction (Unchoose) before trying the next door.",
    overview:
      "Backtracking runs DFS over an implicit decision tree of partial solutions. For subsets, passing a `start` index and advancing to `i + 1` ensures each subset is generated once without duplicates.",
    whyUseful:
      "Provides one reusable 10-line template that unlocks subsets, grid Word Search, and N-Queens.",
    workedExample: {
      title: "Generating all subsets of [1, 2]",
      input: "nums = [1, 2]",
      trace: [
        "dfs(start=0): save []",
        "Choose 1 -> dfs(1): save [1]",
        "Choose 2 -> dfs(2): save [1, 2] -> Unchoose 2",
        "Back at start=0 -> Unchoose 1 -> Choose 2 -> dfs(2): save [2]",
      ],
      output: "[[], [1], [1, 2], [2]]",
    },
    whenToUse: [
      "Problem asks for 'all possible subsets / power set' or constraint placement on grids.",
      "Input constraint n is small (typically n <= 15 or n <= 20).",
    ],
    diagramType: "backtracking_tree",
    walkthroughSteps: [
      {
        title: "Draw the choice at each level",
        detail: "Loop `for (int i = start; i < nums.length; i++)` so earlier indices are never revisited.",
      },
      {
        title: "Copy path on capture and undo after recurse",
        detail: "Call `res.add(new ArrayList<>(path));`, then `path.remove(path.size() - 1);` after the recursive call returns.",
      },
    ],
    keyTakeaways: [
      "Always capture `new ArrayList<>(path)`—never the mutable `path` reference.",
      "Sort input first when skipping duplicate values at the same recursion depth (`i > start && nums[i] == nums[i - 1]`).",
    ],
    commonPitfalls: [
      "Doing `res.add(path)` instead of `res.add(new ArrayList<>(path))`, leaving empty lists at the end.",
      "Forgetting to undo `path.remove(path.size() - 1)`.",
    ],
    codeSnippets: {
      java: `import java.util.ArrayList;
import java.util.List;

class Solution {
    public List<List<Integer>> subsets(int[] nums) {
        List<List<Integer>> res = new ArrayList<>();
        dfs(0, nums, new ArrayList<>(), res);
        return res;
    }

    private void dfs(int start, int[] nums, List<Integer> path, List<List<Integer>> res) {
        res.add(new ArrayList<>(path));
        for (int i = start; i < nums.length; i++) {
            path.add(nums[i]);                    // Choose
            dfs(i + 1, nums, path, res);          // Explore
            path.remove(path.size() - 1);         // Unchoose
        }
    }
}`,
    },
    timeComplexity: "O(n · 2ⁿ)",
    spaceComplexity: "O(n) stack",
    orderIndex: 16,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "recursion-backtracking",
    slug: "backtracking-permutations-and-combinations",
    title: "Backtracking: Permutations & Combinations",
    category: "Trees & Heaps",
    summary: "Distinguish order-invariant combinations (start index) from order-sensitive permutations (used array).",
    intuition: "Picking a 2-person committee treats (Ada, Ben) and (Ben, Ada) as the same combination; awarding Gold & Silver medals treats them as two different permutations.",
    overview:
      "Combinations ignore order—use a `start` index so choices only move forward (`i + 1` for unique items, `i` when reuse is allowed) and prune when remaining elements cannot fill `k`. Permutations care about order—loop `0..n-1` on every depth and guard chosen positions with `boolean[] used`.",
    whyUseful:
      "Prevents the #1 backtracking confusion in interviews: accidentally generating permutations when the problem asks for combinations (or missing orderings).",
    workedExample: {
      title: "combine(3, 2) vs permute([1, 2])",
      input: "n = 3, k = 2 and nums = [1, 2]",
      trace: [
        "combine(3, 2) uses start=1: picks [1,2], [1,3], then start=2 picks [2,3] (3 results)",
        "permute([1, 2]) uses used[]: picks 1 -> used[0]=true -> picks 2 -> [1,2]; unmarks -> picks 2 -> picks 1 -> [2,1]",
      ],
      output: "combine: [[1,2],[1,3],[2,3]] | permute: [[1,2],[2,1]]",
    },
    whenToUse: [
      "Fixed-size k choices or target-sum sets where order does NOT matter -> `start` index (Combinations).",
      "All distinct orderings/arrangements where `[1, 2]` != `[2, 1]` -> `boolean[] used` (Permutations).",
    ],
    diagramType: "backtracking_tree",
    walkthroughSteps: [
      {
        title: "Choose `start` vs `boolean[] used` immediately",
        detail: "Order-invariant -> pass `start`; order-sensitive -> pass `boolean[] used`.",
      },
      {
        title: "Prune unreachable combination branches",
        detail: "In `combine(n, k)`, loop `i <= n - (k - path.size()) + 1` to stop before dead-end tails.",
      },
    ],
    keyTakeaways: [
      "Combinations: C(n, k) outputs, pass `i + 1` (no reuse) or `i` (reuse allowed).",
      "Permutations: n! outputs, reset `used[i] = false` immediately after returning from recursion.",
    ],
    commonPitfalls: [
      "Using `for (int i = 0; i < n; i++)` in Combinations and returning duplicate orderings like `[1,2]` and `[2,1]`.",
      "Forgetting `used[i] = false;` during backtracking, causing subsequent branches to miss valid permutations.",
    ],
    codeSnippets: {
      java: `import java.util.ArrayList;
import java.util.List;

class Solution {
    public List<List<Integer>> combine(int n, int k) {
        List<List<Integer>> res = new ArrayList<>();
        backtrackCombine(1, n, k, new ArrayList<>(), res);
        return res;
    }

    private void backtrackCombine(int start, int n, int k, List<Integer> path, List<List<Integer>> res) {
        if (path.size() == k) {
            res.add(new ArrayList<>(path));
            return;
        }
        int limit = n - (k - path.size()) + 1;
        for (int i = start; i <= limit; i++) {
            path.add(i);
            backtrackCombine(i + 1, n, k, path, res);
            path.remove(path.size() - 1);
        }
    }

    public List<List<Integer>> permute(int[] nums) {
        List<List<Integer>> res = new ArrayList<>();
        backtrackPermute(nums, new boolean[nums.length], new ArrayList<>(), res);
        return res;
    }

    private void backtrackPermute(int[] nums, boolean[] used, List<Integer> path, List<List<Integer>> res) {
        if (path.size() == nums.length) {
            res.add(new ArrayList<>(path));
            return;
        }
        for (int i = 0; i < nums.length; i++) {
            if (used[i]) continue;
            used[i] = true;
            path.add(nums[i]);
            backtrackPermute(nums, used, path, res);
            path.remove(path.size() - 1);
            used[i] = false;
        }
    }
}`,
    },
    timeComplexity: "O(k · C(n, k)) / O(n · n!)",
    spaceComplexity: "O(n) stack",
    orderIndex: 17,
    readTimeMinutes: 6,
  },
];

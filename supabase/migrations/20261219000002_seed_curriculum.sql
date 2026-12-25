-- DSA Path: Idempotent Curriculum Seed Migration
-- Seeds 8 roadmap stages, 17 concepts, and 50 recommended LeetCode questions.

begin;

-- 1. Roadmap Stages
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('foundations', 'Foundations & Complexity', 'Build mental models for time, space, and linear memory', 'Start here before grinding random problems. Learn how to measure algorithm speed with Big-O notation, understand how arrays store data in memory, and write your first clean O(n) solutions.', 1, 4, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('hashing-two-pointers', 'Hashing & Two Pointers', 'Trade space for instant lookups and shrink O(n²) loops', 'Master the two highest-ROI beginner patterns: Hash Maps/Sets for O(1) lookups and Two Pointers for scanning sorted arrays or palindromes without nested loops.', 2, 6, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('sliding-window-stack', 'Sliding Window & Stacks', 'Maintain dynamic subarrays and track history in LIFO order', 'Learn how to reuse work across contiguous subarrays with Sliding Window and handle nested structure or next-greater-element queries using Monotonic Stacks.', 3, 7, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('binary-search-linked-lists', 'Binary Search & Linked Lists', 'Halve search spaces logarithmically and manipulate node pointers', 'Move beyond arrays. Cut search spaces in half with Binary Search (including search on answer spaces) and safely rewire pointers in Singly Linked Lists.', 4, 7, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('trees-and-bst', 'Recursion, Trees & BSTs', 'Think recursively and traverse hierarchical data', 'Build rock-solid confidence with recursion and the call stack, then apply DFS (Pre/In/Post-order) and BFS (Level-order) to Binary Trees and Binary Search Trees.', 5, 8, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('heaps-backtracking', 'Heaps & Backtracking', 'Maintain top-K priorities and explore decision trees cleanly', 'Use Priority Queues (Min/Max Heaps) for streaming Top-K problems, and learn the Choose-Explore-Unchoose template behind subsets, combinations, and permutations.', 6, 8, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('graphs', 'Graphs & Shortest Paths', 'Model networks, grids, dependencies, and weighted routes', 'Represent graphs with adjacency lists, traverse grids and networks with BFS/DFS without infinite loops, detect cycles with Topological Sort, and compute shortest paths.', 7, 9, 'advanced')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, order_index, estimated_hours, difficulty_band)
values ('dynamic-programming', 'Dynamic Programming & Greedy', 'Cache overlapping subproblems and prove optimal local choices', 'Demystify Dynamic Programming by starting from recursion + memoization, converting to bottom-up tables, and contrasting DP with greedy interval strategies.', 8, 10, 'advanced')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;

-- Link prerequisite stages
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'foundations')
where slug = 'hashing-two-pointers';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'hashing-two-pointers')
where slug = 'sliding-window-stack';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'sliding-window-stack')
where slug = 'binary-search-linked-lists';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'binary-search-linked-lists')
where slug = 'trees-and-bst';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees-and-bst')
where slug = 'heaps-backtracking';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'heaps-backtracking')
where slug = 'graphs';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'graphs')
where slug = 'dynamic-programming';

-- 2. Concepts Library
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  'big-o-notation',
  'Big-O Time & Space Complexity',
  'Measure how runtime and memory scale as input size n grows, before writing a single line of code.',
  'Think of Big-O as the growth curve shape, not exact seconds. Whether an operation takes 2 microseconds or 20 microseconds on your laptop matters far less than whether doubling input size n doubles the work (O(n)) or quadruples it (O(n²)).',
  'Big-O notation describes the worst-case upper bound on the number of operations or extra memory an algorithm needs relative to input size n. On LeetCode, constraints like n <= 10^5 immediately tell you which complexities will pass: O(n) or O(n log n) easily passes, while O(n²) will trigger Time Limit Exceeded (TLE).',
  $dsa$[{"title":"Identify the input scale (n)","detail":"Read the problem constraints first. If n <= 10^5, an O(n²) nested loop does ~10^10 operations and will time out.","visual":"n = 10^5  ->  O(n): 10^5 ops | O(n log n): ~1.7*10^6 ops | O(n^2): 10^10 ops (TLE)"},{"title":"Drop constants and lower-order terms","detail":"Two sequential loops over n elements perform 2n steps, which simplifies to O(n). One loop inside another over n elements simplifies to O(n²)."},{"title":"Count auxiliary space separately","detail":"Space complexity measures extra memory you allocate (like a Hash Map or recursion stack), usually excluding the input and required output."}]$dsa$::jsonb,
  $dsa$["O(1) Constant: hash table lookup, array index access.","O(log n) Logarithmic: binary search halving the search space each step.","O(n) Linear: single pass with Hash Map, Two Pointers, or Sliding Window.","O(n log n) Linearithmic: efficient sorting (Merge Sort, Timsort) or heap sort.","O(n²) Quadratic: nested loops comparing pairs—often optimizable with hashing or sorting."]$dsa$::jsonb,
  $dsa$["Calling built-in methods like array.includes() or string concatenation inside a loop and forgetting they add another O(n) factor.","Assuming O(1) space when recursion implicitly uses O(n) call stack frames."]$dsa$::jsonb,
  $dsa${"python":"# O(n^2) brute force vs O(n) Hash Set lookup\ndef has_duplicate_slow(nums: list[int]) -> bool:\n    for i in range(len(nums)):\n        for j in range(i + 1, len(nums)):\n            if nums[i] == nums[j]:\n                return True\n    return False\n\ndef has_duplicate_fast(nums: list[int]) -> bool:\n    seen = set()\n    for num in nums:  # O(n) time, O(n) space\n        if num in seen:\n            return True\n        seen.add(num)\n    return False","typescript":"// O(n^2) brute force vs O(n) Set lookup\nfunction hasDuplicateFast(nums: number[]): boolean {\n  const seen = new Set<number>();\n  for (const num of nums) {\n    if (seen.has(num)) return true; // O(1) average lookup\n    seen.add(num);\n  }\n  return false;\n}"}$dsa$::jsonb,
  'O(1) to O(2ⁿ)',
  'O(1) to O(n)',
  1,
  7
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  'arrays-and-memory',
  'Arrays & Contiguous Memory',
  'Understand why indexing is instant O(1), why inserting at the front is O(n), and how prefix state avoids repeated work.',
  'An array is like numbered lockers side by side in a hallway. Because every locker has the same width and sits right next to the previous one, you can jump straight to locker #42 in one step without opening lockers #0 through #41.',
  'Arrays store elements sequentially in contiguous memory blocks. Random access by index arr[i] takes O(1) time via base_address + i * element_size. Dynamic arrays (Python list, JS Array) append at the end in amortized O(1) time, while inserting or deleting at index 0 requires shifting every element right or left in O(n) time.',
  $dsa$[{"title":"Random access vs shifting","detail":"Reading or updating arr[i] is O(1). Shifting elements via arr.shift() or list.insert(0, x) costs O(n) because all following items move.","visual":"Index:  [ 0 ] [ 1 ] [ 2 ] [ 3 ]\nValue:  [ 4 ] [ 8 ] [ 15] [ 16]  -> O(1) jump to index 2"},{"title":"Avoid repeated subarray re-summing","detail":"When building running totals or checking complements, carry state forward in one pass rather than slicing or re-iterating."}]$dsa$::jsonb,
  $dsa$["Index lookup and end-append are O(1) amortized.","Inserting or removing from the middle or start is O(n).","Running sums and complement lookups turn nested array scans into single passes."]$dsa$::jsonb,
  $dsa$["Slicing arr[i:j] inside a loop unknowingly allocates O(j - i) memory and time every iteration.","Off-by-one errors when indexing the last element (len - 1) or pre-allocating size 2 * n."]$dsa$::jsonb,
  $dsa${"python":"def running_sum(nums: list[int]) -> list[int]:\n    result = []\n    total = 0\n    for num in nums:\n        total += num\n        result.append(total)\n    return result","typescript":"function runningSum(nums: number[]): number[] {\n  const result = new Array<number>(nums.length);\n  let total = 0;\n  for (let i = 0; i < nums.length; i++) {\n    total += nums[i];\n    result[i] = total;\n  }\n  return result;\n}"}$dsa$::jsonb,
  'O(1) access, O(n) scan',
  'O(1) auxiliary',
  2,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  'hash-maps-and-sets',
  'Hash Maps & Hash Sets',
  'Trade O(n) memory for average O(1) membership checks, frequency counting, and grouping by canonical keys.',
  'A Hash Map is a coat-check counter with an instant claim ticket formula: instead of searching every rack linearly to find your coat, the hash function points directly to the exact hook number.',
  'Hash Sets track unique presence (seen items), while Hash Maps associate keys with values (indices, frequencies, or groups). Whenever a brute-force solution repeatedly asks ''have I seen X before?'' or ''how many times did X appear?'', a Hash Map or Hash Set removes the inner O(n) scan.',
  $dsa$[{"title":"Choose Set vs Map","detail":"Use a Set when you only care whether an item exists. Use a Map when you need counts, indices, or grouped items."},{"title":"Design canonical keys for grouping","detail":"For problems like Group Anagrams, transform each item into a normalized signature (e.g., character count tuple) so variants collide on the same bucket.","visual":"\"eat\" -> count[a:1, e:1, t:1] -> [\"eat\", \"tea\", \"ate\"]"}]$dsa$::jsonb,
  $dsa$["Average O(1) insert, lookup, and delete.","Complement lookup pattern: check if (target - current) is already in the map.","Bucket sort combined with frequency maps achieves O(n) Top-K selection."]$dsa$::jsonb,
  $dsa$["Using a mutable array/list directly as a Map key in JS/Python instead of an immutable string or tuple.","Forgetting to check both presence and index difference when duplicates are disallowed."]$dsa$::jsonb,
  $dsa${"python":"from collections import defaultdict\n\ndef group_anagrams(strs: list[str]) -> list[list[str]]:\n    groups: dict[tuple[int, ...], list[str]] = defaultdict(list)\n    for word in strs:\n        counts = [0] * 26\n        for ch in word:\n            counts[ord(ch) - ord(\"a\")] += 1\n        groups[tuple(counts)].append(word)\n    return list(groups.values())","typescript":"function groupAnagrams(strs: string[]): string[][] {\n  const groups = new Map<string, string[]>();\n  for (const word of strs) {\n    const counts = new Array<number>(26).fill(0);\n    for (let i = 0; i < word.length; i++) {\n      counts[word.charCodeAt(i) - 97]++;\n    }\n    const key = counts.join(\"#\");\n    const bucket = groups.get(key) ?? [];\n    bucket.push(word);\n    groups.set(key, bucket);\n  }\n  return Array.from(groups.values());\n}"}$dsa$::jsonb,
  'O(1) avg lookup',
  'O(n)',
  3,
  8
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  'two-pointers-pattern',
  'Two Pointers Technique',
  'Coordinate two indices (converging or same-direction) to solve pair, palindrome, and partitioning tasks in O(1) extra space.',
  'Imagine two people standing at opposite ends of a sorted bookshelf looking for two books whose prices sum to $20. If the pair is too expensive, only the person on the right can step left to lower the sum.',
  'Two Pointers replaces nested loops by moving two indices through an array or string according to a deterministic rule. Converging pointers start at left = 0 and right = n - 1 and move inward; sorted arrays guarantee that every discarded step cannot contain a valid better solution.',
  $dsa$[{"title":"Verify monotonicity or symmetry","detail":"Converging pointers work when inputs are symmetric (palindromes) or sorted (pair/triplet sums), or when an area/bound depends on the weaker edge.","visual":"L -> [ 1, 3, 4, 7, 10 ] <- R   (1 + 10 = 11 > 9 => move R left)"},{"title":"Skip duplicates carefully when needed","detail":"In 3Sum, advance past equal consecutive values after recording a valid triplet so results contain no duplicates."}]$dsa$::jsonb,
  $dsa$["Reduces pair searches on sorted arrays from O(n²) to O(n) with O(1) space.","Always prove which pointer movement safely eliminates impossible candidates.","Combine with sorting (O(n log n)) when input isn't pre-sorted and O(1) space is desired."]$dsa$::jsonb,
  $dsa$["Using while (left <= right) when two distinct indices are required (use left < right).","Forgetting to move BOTH pointers or skip consecutive duplicates in 3Sum."]$dsa$::jsonb,
  $dsa${"python":"def two_sum_sorted(numbers: list[int], target: int) -> list[int]:\n    left, right = 0, len(numbers) - 1\n    while left < right:\n        curr = numbers[left] + numbers[right]\n        if curr == target:\n            return [left + 1, right + 1]\n        if curr < target:\n            left += 1\n        else:\n            right -= 1\n    return []","typescript":"function twoSumSorted(numbers: number[], target: number): number[] {\n  let left = 0;\n  let right = numbers.length - 1;\n  while (left < right) {\n    const sum = numbers[left] + numbers[right];\n    if (sum === target) return [left + 1, right + 1];\n    if (sum < target) left++;\n    else right--;\n  }\n  return [];\n}"}$dsa$::jsonb,
  'O(n)',
  'O(1)',
  4,
  8
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  'sliding-window-pattern',
  'Sliding Window Pattern',
  'Maintain a contiguous subarray/substring [left..right] incrementally in O(n) total time.',
  'Instead of recounting every passenger on a train every time the train moves one station forward, simply subtract the passenger who stepped off at the back and add the one who boarded at the front.',
  'Sliding Window maintains a dynamic range [left, right] over contiguous arrays or strings. As right advances one element per iteration, you update window state incrementally. Whenever a constraint breaks (or stays satisfied in min-window problems), advance left until the invariant is restored.',
  $dsa$[{"title":"Expand the right boundary","detail":"Add nums[right] or s[right] into your window summary (sum, Set, or frequency Map)."},{"title":"Shrink the left boundary while invalid","detail":"Each element enters via right once and leaves via left at most once—guaranteeing O(n) amortized total operations.","visual":"[a b c] a b  ->  duplicate 'a' enters  ->  shrink L  ->  a [b c a] b"},{"title":"Record the best valid window","detail":"Update maxLen = max(maxLen, right - left + 1) after restoring validity (or minLen inside the shrink loop for minimum window problems)."}]$dsa$::jsonb,
  $dsa$["Always applies to contiguous subarrays or substrings.","Every index is visited at most twice (once by right, once by left) => O(n).","Window length is always right - left + 1."]$dsa$::jsonb,
  $dsa$["Forgetting to decrement or delete characters from the frequency map when incrementing left.","Trying to apply sliding window when negative numbers break monotonicity of sums."]$dsa$::jsonb,
  $dsa${"python":"def length_of_longest_substring(s: str) -> int:\n    window: set[str] = set()\n    left = 0\n    best = 0\n    for right, ch in enumerate(s):\n        while ch in window:\n            window.remove(s[left])\n            left += 1\n        window.add(ch)\n        best = max(best, right - left + 1)\n    return best","typescript":"function lengthOfLongestSubstring(s: string): number {\n  const window = new Set<string>();\n  let left = 0;\n  let best = 0;\n  for (let right = 0; right < s.length; right++) {\n    while (window.has(s[right])) {\n      window.delete(s[left]);\n      left++;\n    }\n    window.add(s[right]);\n    best = Math.max(best, right - left + 1);\n  }\n  return best;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(k) window state',
  5,
  9
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  'stacks-and-monotonic-stack',
  'Stacks & Monotonic Stacks',
  'Process nested structures in Last-In-First-Out order and answer ''next warmer/greater element'' queries in O(n).',
  'A stack is a pile of plates: the plate you placed last sits right on top and is the first one you pick up. A monotonic stack keeps plates stacked strictly from largest to smallest—whenever a bigger plate arrives, smaller plates underneath get popped and resolved.',
  'Stacks enforce LIFO (Last-In, First-Out) ordering, making them ideal for matching nested brackets, undo histories, and expression parsing. A Monotonic Stack goes a step further by keeping elements in sorted (increasing or decreasing) order so each element is pushed once and popped at most once in O(n) total time.',
  $dsa$[{"title":"Matching Stack for nesting","detail":"Push opening tokens; when a closing token arrives, verify the top matches and pop it."},{"title":"Monotonic Stack for Next Greater Element","detail":"Store indices waiting for a larger value. When nums[i] > nums[stack[-1]], pop waiting indices and record i - prevIdx.","visual":"Temps: [73, 74, 75, 71, 69, 72] -> 72 resolves indices for 69 (+1) and 71 (+2)"}]$dsa$::jsonb,
  $dsa$["Push and pop are O(1); monotonic stack runs in O(n) amortized overall.","Store indices (not just values) when you need distances or widths.","Check stack non-empty before peeking or popping."]$dsa$::jsonb,
  $dsa$["Popping from an empty stack without checking length > 0 first.","Forgetting to check that the stack is empty at the end of Valid Parentheses."]$dsa$::jsonb,
  $dsa${"python":"def daily_temperatures(temps: list[int]) -> list[int]:\n    ans = [0] * len(temps)\n    stack: list[int] = []  # indices with decreasing temperatures\n    for i, t in enumerate(temps):\n        while stack and t > temps[stack[-1]]:\n            prev = stack.pop()\n            ans[prev] = i - prev\n        stack.append(i)\n    return ans","typescript":"function dailyTemperatures(temps: number[]): number[] {\n  const ans = new Array<number>(temps.length).fill(0);\n  const stack: number[] = [];\n  for (let i = 0; i < temps.length; i++) {\n    while (stack.length > 0 && temps[i] > temps[stack[stack.length - 1]]) {\n      const prev = stack.pop()!;\n      ans[prev] = i - prev;\n    }\n    stack.push(i);\n  }\n  return ans;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(n)',
  6,
  9
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  'binary-search-pattern',
  'Binary Search & Search Spaces',
  'Cut sorted arrays—and monotonic answer ranges—in half repeatedly in O(log n) without off-by-one bugs.',
  'Looking up ''Miller'' in a paper dictionary? You open right to the middle (''M''), see if you overshot or undershot, and discard half the pages in a single glance.',
  'Binary Search applies to any monotonic predicate: sorted arrays, rotated sorted arrays, or feasibility functions f(x) -> boolean (e.g., ''Can Koko eat all bananas at speed k within h hours?''). Picking one consistent boundary convention like inclusive [left, right] eliminates infinite loops.',
  $dsa$[{"title":"Maintain clear inclusive bounds [left, right]","detail":"Use mid = left + Math.floor((right - left) / 2) to avoid integer overflow and ensure mid strictly shrinks when updating left = mid + 1 or right = mid - 1.","visual":"[ 1, 3, 5, 7, 9, 11 ]  target=7  -> mid=2 (5 < 7) -> search [7, 9, 11]"},{"title":"Binary search on the answer space","detail":"When asked for the minimum speed/capacity/days that works, identify [minAnswer, maxAnswer] and check feasibility(mid) inside the loop."}]$dsa$::jsonb,
  $dsa$["Halving N items takes at most log2(N) steps (~20 steps for 1,000,000 items).","In rotated sorted arrays, at least one half [left..mid] or [mid..right] is always sorted.","Binary search on answer space turns optimization into a yes/no feasibility check."]$dsa$::jsonb,
  $dsa$["Writing left = mid or right = mid inside while (left <= right), causing an infinite loop.","Using < instead of <= in rotated-array checks when left == mid."]$dsa$::jsonb,
  $dsa${"python":"def binary_search(nums: list[int], target: int) -> int:\n    left, right = 0, len(nums) - 1\n    while left <= right:\n        mid = left + (right - left) // 2\n        if nums[mid] == target:\n            return mid\n        if nums[mid] < target:\n            left = mid + 1\n        else:\n            right = mid - 1\n    return -1","typescript":"function binarySearch(nums: number[], target: number): number {\n  let left = 0;\n  let right = nums.length - 1;\n  while (left <= right) {\n    const mid = left + Math.floor((right - left) / 2);\n    if (nums[mid] === target) return mid;\n    if (nums[mid] < target) left = mid + 1;\n    else right = mid - 1;\n  }\n  return -1;\n}"}$dsa$::jsonb,
  'O(log n)',
  'O(1)',
  7,
  8
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  'linked-lists-fast-slow',
  'Singly Linked Lists & Fast/Slow Pointers',
  'Rewire next pointers safely using dummy sentinel nodes and locate midpoints or cycles with Floyd''s Tortoise & Hare.',
  'A linked list is a scavenger hunt: each clue card only tells you the address of the next clue. Before changing where a card points, write down its old destination so you don''t lose the rest of the trail.',
  'Unlike arrays, linked lists allocate nodes non-contiguously connected via .next references. You cannot jump to index i in O(1), but you can splice or reverse links in O(1) without shifting elements. Sentinel dummy nodes simplify head mutations, and Fast (2x) + Slow (1x) pointers find midpoints and cycles in O(1) memory.',
  $dsa$[{"title":"Save next before rewiring","detail":"When reversing links: nextNode = curr.next; curr.next = prev; prev = curr; curr = nextNode.","visual":"null <- [1] <- [2]   [3] -> [4] -> null\n               prev  curr  next"},{"title":"Use a dummy node when building lists","detail":"Attach merged nodes onto dummy.next so you never need special if (!head) logic."},{"title":"Fast & Slow pointers","detail":"When fast moves 2 steps per slow's 1 step, slow lands on the middle when fast hits the end, or they collide inside any cycle."}]$dsa$::jsonb,
  $dsa$["Always check fast && fast.next before advancing fast = fast.next.next.","Dummy sentinel nodes eliminate 90% of head-edge-case bugs.","Combining midpoint + reverse + interleave solves complex list rearrangements in O(1) space."]$dsa$::jsonb,
  $dsa$["Overwriting curr.next before saving it in a temporary variable.","Creating accidental cycles by leaving the tail of a split list pointing to the second half."]$dsa$::jsonb,
  $dsa${"python":"def reverse_list(head):\n    prev, curr = None, head\n    while curr:\n        nxt = curr.next\n        curr.next = prev\n        prev = curr\n        curr = nxt\n    return prev","typescript":"function reverseList(head: ListNode | null): ListNode | null {\n  let prev: ListNode | null = null;\n  let curr = head;\n  while (curr !== null) {\n    const next = curr.next;\n    curr.next = prev;\n    prev = curr;\n    curr = next;\n  }\n  return prev;\n}"}$dsa$::jsonb,
  'O(n) traversal',
  'O(1)',
  8,
  8
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  'recursion-and-call-stack',
  'Recursion & The Call Stack',
  'Trust recursive subproblems using a clear base case, smaller subproblem transition, and return contract.',
  'Recursion is like delegating to a trusted assistant: if you know how to solve the tiniest base case (an empty box or 1 item) and how to combine your assistant''s answers for smaller boxes, you don''t need to micromanage every nested box.',
  'Every recursive function pushes a frame onto the call stack containing local variables and its return address. Defining (1) the base case that stops recursion and (2) the state progression toward that base case prevents stack overflows and unlocks trees, backtracking, and DP.',
  $dsa$[{"title":"Define the base case first","detail":"Decide what happens on null, 0, or a leaf node before writing recursive calls."},{"title":"Assume the recursive call works","detail":"Trust that solve(child) correctly handles the child subtree, then combine left and right results cleanly."}]$dsa$::jsonb,
  $dsa$["Every recursive call uses O(depth) stack memory.","Base cases stop infinite recursion and stack overflow.","Decide whether work happens top-down (pre-order) or bottom-up (post-order)."]$dsa$::jsonb,
  $dsa$["Missing or unreachable base cases.","Mutating shared global state accidentally across sibling branches without resetting."]$dsa$::jsonb,
  $dsa${"python":"def invert_tree(root):\n    if not root:\n        return None\n    root.left, root.right = invert_tree(root.right), invert_tree(root.left)\n    return root","typescript":"function invertTree(root: TreeNode | null): TreeNode | null {\n  if (!root) return null;\n  const left = invertTree(root.left);\n  const right = invertTree(root.right);\n  root.left = right;\n  root.right = left;\n  return root;\n}"}$dsa$::jsonb,
  'O(nodes)',
  'O(height)',
  9,
  7
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  'binary-trees-dfs-bfs',
  'Binary Trees: DFS & BFS Traversals',
  'Navigate trees vertically with Depth-First Search (Pre/In/Post-order) or layer-by-layer with Queue-based BFS.',
  'DFS explores one family lineage all the way down to the youngest descendant before backtracking; BFS visits every generation across the whole tree one level at a time.',
  'Binary trees are acyclic graphs where each node has at most two children (left and right). DFS uses recursion (or an explicit stack) and excels at height, path sum, and subtree comparisons. BFS uses a FIFO queue and excels at level-order grouping and finding the shortest path to a leaf.',
  $dsa$[{"title":"Pick DFS order by when you process root","detail":"Pre-order (root, left, right) passes info top-down; In-order (left, root, right) sorts a BST; Post-order (left, right, root) aggregates child results bottom-up."},{"title":"Snapshot queue size for Level-Order BFS","detail":"Capture levelSize = queue.length before looping so newly enqueued children stay grouped into the next level.","visual":"Level 0: [3] -> Level 1: [9, 20] -> Level 2: [15, 7]"}]$dsa$::jsonb,
  $dsa$["DFS space is O(h) (O(log n) balanced, O(n) skewed).","BFS space is O(w) where w is the widest level (up to O(n/2)).","Capturing levelSize cleanly separates BFS waves."]$dsa$::jsonb,
  $dsa$["Using array.shift() carelessly in huge JS queues (prefer index pointer head++ for true O(1) dequeue).","Checking queue.length dynamically inside the level loop instead of saving levelSize."]$dsa$::jsonb,
  $dsa${"python":"from collections import deque\n\ndef level_order(root) -> list[list[int]]:\n    if not root:\n        return []\n    res, q = [], deque([root])\n    while q:\n        level = []\n        for _ in range(len(q)):\n            node = q.popleft()\n            level.append(node.val)\n            if node.left: q.append(node.left)\n            if node.right: q.append(node.right)\n        res.append(level)\n    return res","typescript":"function levelOrder(root: TreeNode | null): number[][] {\n  if (!root) return [];\n  const res: number[][] = [];\n  const queue: TreeNode[] = [root];\n  let head = 0;\n  while (head < queue.length) {\n    const levelSize = queue.length - head;\n    const level: number[] = [];\n    for (let i = 0; i < levelSize; i++) {\n      const node = queue[head++];\n      level.push(node.val);\n      if (node.left) queue.push(node.left);\n      if (node.right) queue.push(node.right);\n    }\n    res.push(level);\n  }\n  return res;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(h) DFS / O(n) BFS',
  10,
  9
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  'binary-search-trees',
  'Binary Search Trees (BST)',
  'Leverage the BST ordering invariant: every left descendant is strictly smaller and every right descendant is strictly larger.',
  'A BST is Binary Search frozen into tree pointers: at every node you immediately know whether your target lives exclusively left or exclusively right.',
  'In a valid BST, it isn''t enough for node.left.val < node.val—ALL nodes in the entire left subtree must be less than node.val. Passing (minBound, maxBound) top-down validates the invariant, and an In-Order traversal naturally produces values in sorted ascending sequence.',
  $dsa$[{"title":"Pass strict (low, high) intervals downward","detail":"Going left updates high = node.val; going right updates low = node.val."},{"title":" exploit In-Order sorting","detail":"Visiting left -> node -> right yields elements in ascending order, solving Kth Smallest without sorting."}]$dsa$::jsonb,
  $dsa$["Search, insert, and LCA take O(h) time (O(log n) when balanced).","In-Order traversal of a BST is always sorted ascending.","Always enforce ancestor bounds, not just immediate child comparisons."]$dsa$::jsonb,
  $dsa$["Validating a BST by checking only root.left.val < root.val < root.right.val (fails on deep right child of left subtree).","Assuming a BST is always balanced—worst-case skewed height is O(n)."]$dsa$::jsonb,
  $dsa${"python":"def is_valid_bst(root, low=float(\"-inf\"), high=float(\"inf\")) -> bool:\n    if not root:\n        return True\n    if not (low < root.val < high):\n        return False\n    return (\n        is_valid_bst(root.left, low, root.val)\n        and is_valid_bst(root.right, root.val, high)\n    )","typescript":"function isValidBST(\n  root: TreeNode | null,\n  low = -Infinity,\n  high = Infinity\n): boolean {\n  if (!root) return true;\n  if (root.val <= low || root.val >= high) return false;\n  return (\n    isValidBST(root.left, low, root.val) &&\n    isValidBST(root.right, root.val, high)\n  );\n}"}$dsa$::jsonb,
  'O(h) search, O(n) validate',
  'O(h)',
  11,
  8
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  'heaps-and-priority-queues',
  'Heaps & Priority Queues',
  'Access the minimum or maximum item in O(1) and push/pop priorities in O(log n) for Top-K and K-way merges.',
  'An emergency room triage desk doesn''t serve patients strictly in arrival order nor re-sort the entire waiting room every minute—it uses a priority queue so the most urgent case is always right at the top.',
  'A Binary Heap is a complete binary tree stored compactly inside an array where every parent is <= its children (Min Heap) or >= its children (Max Heap). Pushing or popping bubbles elements along the tree height in O(log n). To keep the Top-K largest elements, maintain a Min Heap of size K so anything smaller gets evicted immediately.',
  $dsa$[{"title":"Min Heap for Kth Largest","detail":"Keep at most K elements in a Min Heap; whenever size > K, pop the smallest. The Kth largest remains at index 0.","visual":"Stream [4, 5, 8, 2], k=3 -> MinHeap keeps [4, 5, 8] -> top = 4 (3rd largest)"},{"title":"Simulate Max Heap cleanly in Python","detail":"Python's heapq is a Min Heap—negate numbers (-x) on push and pop to emulate a Max Heap cleanly."}]$dsa$::jsonb,
  $dsa$["Peek min/max in O(1); push and pop in O(log n); heapify array in O(n).","Top-K Largest uses a Min Heap of size K; Top-K Smallest uses a Max Heap of size K.","Essential building block for Merge K Sorted Lists and Dijkstra's algorithm."]$dsa$::jsonb,
  $dsa$["Using a Max Heap of size N when a Min Heap of size K saves both memory (O(K)) and time (O(N log K)).","Forgetting that JavaScript/TypeScript lacks a built-in Heap in the standard library (implement a tiny binary heap helper)."]$dsa$::jsonb,
  $dsa${"python":"import heapq\n\ndef find_kth_largest(nums: list[int], k: int) -> int:\n    min_heap: list[int] = []\n    for num in nums:\n        heapq.heappush(min_heap, num)\n        if len(min_heap) > k:\n            heapq.heappop(min_heap)\n    return min_heap[0]","typescript":"// Compact MinHeap pattern for TypeScript interviews\nclass MinHeap {\n  private data: number[] = [];\n  get size() { return this.data.length; }\n  peek() { return this.data[0]; }\n  push(val: number) {\n    this.data.push(val);\n    let i = this.data.length - 1;\n    while (i > 0) {\n      const p = (i - 1) >> 1;\n      if (this.data[p] <= this.data[i]) break;\n      [this.data[p], this.data[i]] = [this.data[i], this.data[p]];\n      i = p;\n    }\n  }\n  pop(): number | undefined {\n    const top = this.data[0];\n    const last = this.data.pop();\n    if (this.data.length && last !== undefined) {\n      this.data[0] = last;\n      let i = 0;\n      while (true) {\n        let smallest = i;\n        const l = 2 * i + 1, r = 2 * i + 2;\n        if (l < this.data.length && this.data[l] < this.data[smallest]) smallest = l;\n        if (r < this.data.length && this.data[r] < this.data[smallest]) smallest = r;\n        if (smallest === i) break;\n        [this.data[i], this.data[smallest]] = [this.data[smallest], this.data[i]];\n        i = smallest;\n      }\n    }\n    return top;\n  }\n}"}$dsa$::jsonb,
  'O(log k) push/pop',
  'O(k)',
  12,
  9
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  'backtracking-decision-trees',
  'Backtracking & Decision Trees',
  'Systematically explore all valid choices using the Choose → Explore → Unchoose template.',
  'Think of navigating a maze with chalk: at every fork you walk down one hallway (Choose), explore to see if it reaches an exit (Explore), and erase your footsteps back to the fork before trying the next hallway (Unchoose).',
  'Backtracking performs depth-first search over an implicit decision tree of partial solutions. Whenever a branch violates constraints, prune it early instead of generating invalid candidates. Always clone mutable path arrays when recording a valid leaf result.',
  $dsa$[{"title":"Draw the decision tree first","detail":"Decide what choice happens at each recursion level: include/exclude element i (Subsets), or pick next element >= start (Combinations), or pick any unused element (Permutations).","visual":"[] -> [1] -> [1,2] -> pop -> [1] -> [1,3] -> pop -> [] -> [2] ..."},{"title":"Copy path at base case","detail":"Push [...path] or path.copy() into results—never push the live mutable reference itself."}]$dsa$::jsonb,
  $dsa$["Template: if (goal) save copy; for choice in candidates: choose, recurse, unchoose.","Passing a start index prevents duplicate combinations like [1,2] and [2,1].","Sorting candidates lets you skip consecutive duplicates and break early when remaining < 0."]$dsa$::jsonb,
  $dsa$["Appending path directly to results (later pops mutate every saved snapshot into empty []).","Forgetting to restore state (pop / used[i] = false) before moving to the next branch."]$dsa$::jsonb,
  $dsa${"python":"def subsets(nums: list[int]) -> list[list[int]]:\n    res: list[list[int]] = []\n    path: list[int] = []\n\n    def dfs(start: int) -> None:\n        res.append(path.copy())\n        for i in range(start, len(nums)):\n            path.append(nums[i])\n            dfs(i + 1)\n            path.pop()\n\n    dfs(0)\n    return res","typescript":"function subsets(nums: number[]): number[][] {\n  const res: number[][] = [];\n  const path: number[] = [];\n\n  function dfs(start: number) {\n    res.push([...path]);\n    for (let i = start; i < nums.length; i++) {\n      path.push(nums[i]);\n      dfs(i + 1);\n      path.pop();\n    }\n  }\n\n  dfs(0);\n  return res;\n}"}$dsa$::jsonb,
  'O(n · 2ⁿ) / O(n · n!)',
  'O(n) recursion stack',
  13,
  9
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  'graphs-bfs-dfs',
  'Graphs: Adjacency Lists, BFS & DFS',
  'Model grids and networks cleanly and prevent infinite loops on cycles using a visited set.',
  'Unlike trees, graphs have no guaranteed root and can contain cycles—so walking without dropping breadcrumbs (a visited Set) means walking in circles forever.',
  'Graphs consist of vertices (V) and edges (E). Most interview graphs are sparse and best represented as an Adjacency List (Map from node to neighbors), or implicitly as a 2D grid with 4 directional offsets. Use DFS to count connected components or clone structures; use BFS to find shortest unweighted distances or simulate simultaneous spreading.',
  $dsa$[{"title":"Mark visited BEFORE or AS you enqueue","detail":"In BFS, mark a neighbor visited immediately when pushing it to the queue—not when popping—otherwise the same node gets enqueued multiple times."},{"title":"Use directional vectors on grids","detail":"Define dirs = [[1,0], [-1,0], [0,1], [0,-1]] and check bounds 0 <= nr < rows && 0 <= nc < cols cleanly."}]$dsa$::jsonb,
  $dsa$["Always track visited nodes to avoid infinite loops on cycles.","Multi-source BFS initializes the queue with all starting sources at distance 0.","Time complexity for graph BFS/DFS is O(V + E)."]$dsa$::jsonb,
  $dsa$["Marking nodes visited on pop instead of push in BFS, causing duplicate queue entries and TLE.","Mutating input grid cells without realizing whether callers allow in-place modification."]$dsa$::jsonb,
  $dsa${"python":"def num_islands(grid: list[list[str]]) -> int:\n    rows, cols = len(grid), len(grid[0])\n    islands = 0\n\n    def dfs(r: int, c: int) -> None:\n        if r < 0 or c < 0 or r >= rows or c >= cols or grid[r][c] != \"1\":\n            return\n        grid[r][c] = \"0\"\n        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):\n            dfs(r + dr, c + dc)\n\n    for r in range(rows):\n        for c in range(cols):\n            if grid[r][c] == \"1\":\n                islands += 1\n                dfs(r, c)\n    return islands","typescript":"function numIslands(grid: string[][]): number {\n  const rows = grid.length;\n  const cols = grid[0].length;\n  let islands = 0;\n\n  function dfs(r: number, c: number) {\n    if (r < 0 || c < 0 || r >= rows || c >= cols || grid[r][c] !== \"1\") return;\n    grid[r][c] = \"0\";\n    dfs(r + 1, c);\n    dfs(r - 1, c);\n    dfs(r, c + 1);\n    dfs(r, c - 1);\n  }\n\n  for (let r = 0; r < rows; r++) {\n    for (let c = 0; c < cols; c++) {\n      if (grid[r][c] === \"1\") {\n        islands++;\n        dfs(r, c);\n      }\n    }\n  }\n  return islands;\n}"}$dsa$::jsonb,
  'O(V + E)',
  'O(V)',
  14,
  9
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  'topological-sort-and-union-find',
  'Topological Sort & Shortest Paths',
  'Order prerequisite DAGs with Kahn''s algorithm and compute weighted shortest paths with Dijkstra.',
  'To graduate without violating prerequisites, you always take courses that currently have zero unmet prerequisites, then unlock the courses waiting on them. If students get stuck with unmet classes, there''s a circular dependency.',
  'Directed Acyclic Graphs (DAGs) represent dependencies like course prerequisites or build tasks. Kahn''s Topological Sort tracks each vertex''s in-degree (number of prerequisites) and processes in-degree-0 nodes via BFS. For weighted graphs with non-negative edges, Dijkstra''s algorithm replaces the BFS queue with a Min Heap ordered by total distance.',
  $dsa$[{"title":"Kahn's Algorithm (In-Degree BFS)","detail":"Build adjacency list prereq -> nextCourses and indegree[nextCourse]++. Enqueue all nodes with indegree 0 and decrement neighbors as you pop.","visual":"indegree=[0, 1, 1] -> pop 0 -> unlock 1 -> pop 1 -> unlock 2 -> processed == N!"},{"title":"Dijkstra's Relaxation","detail":"Pop the closest unvisited node u from the Min Heap, update dist[v] = min(dist[v], dist[u] + weight), and push improved distances."}]$dsa$::jsonb,
  $dsa$["If Topological Sort processes fewer than V nodes, the graph contains a cycle.","Dijkstra requires non-negative edge weights and runs in O(E log V).","Always check if a popped heap distance is stale (d > dist[u]) before relaxing neighbors."]$dsa$::jsonb,
  $dsa$["Reversing directed edge direction when building prerequisites (verify [course, prereq] vs [prereq, course]).","Using Dijkstra on graphs with negative edge weights (use Bellman-Ford instead)."]$dsa$::jsonb,
  $dsa${"python":"from collections import deque\n\ndef can_finish(num_courses: int, prerequisites: list[list[int]]) -> bool:\n    adj = [[] for _ in range(num_courses)]\n    indegree = [0] * num_courses\n    for course, pre in prerequisites:\n        adj[pre].append(course)\n        indegree[course] += 1\n\n    q = deque([i for i in range(num_courses) if indegree[i] == 0])\n    taken = 0\n    while q:\n        curr = q.popleft()\n        taken += 1\n        for nxt in adj[curr]:\n            indegree[nxt] -= 1\n            if indegree[nxt] == 0:\n                q.append(nxt)\n    return taken == num_courses","typescript":"function canFinish(numCourses: number, prerequisites: number[][]): boolean {\n  const adj: number[][] = Array.from({ length: numCourses }, () => []);\n  const indegree = new Array<number>(numCourses).fill(0);\n  for (const [course, pre] of prerequisites) {\n    adj[pre].push(course);\n    indegree[course]++;\n  }\n  const queue: number[] = [];\n  for (let i = 0; i < numCourses; i++) {\n    if (indegree[i] === 0) queue.push(i);\n  }\n  let head = 0;\n  while (head < queue.length) {\n    const curr = queue[head++];\n    for (const next of adj[curr]) {\n      indegree[next]--;\n      if (indegree[next] === 0) queue.push(next);\n    }\n  }\n  return queue.length === numCourses;\n}"}$dsa$::jsonb,
  'O(V + E) / O(E log V)',
  'O(V + E)',
  15,
  10
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'dynamic-programming-1d-2d',
  'Dynamic Programming: Memoization & Tabulation',
  'Eliminate redundant exponential subproblem work by caching state transitions in a 1D or 2D table.',
  'If someone asks you ''what is 1+1+1+1+1?'' and you say ''5'', then they write ''+ 1'' at the end, you don''t recount from zero—you remember ''5'' and just add 1.',
  'Dynamic Programming applies whenever a problem exhibits (1) Optimal Substructure (an optimal answer builds from optimal sub-answers) and (2) Overlapping Subproblems (the same state is computed repeatedly). Start by defining the state (e.g., dp[i] = best answer using first i items), write the recurrence relation, set base cases, and compute iteratively or with memoization.',
  $dsa$[{"title":"Define what dp[state] means in plain English","detail":"Never write a DP loop before writing a comment stating exact state semantics—e.g. dp[a] = fewest coins to make amount a."},{"title":"Write recurrence + base cases","detail":"Express dp[i] purely in terms of already-computed smaller states like dp[i - 1] and dp[i - 2].","visual":"Coins [1,2,5], target=6: dp=[0, 1, 1, 2, 2, 1, 2]"},{"title":"Optimize space when only previous row/states matter","detail":"1D recurrences using only i - 1 and i - 2 compress from O(n) array to O(1) two variables."}]$dsa$::jsonb,
  $dsa$["Top-Down = Recursion + Memoization cache; Bottom-Up = Iterative table filling.","1D DP solves step sequences and unbounded coin sums; 2D DP aligns two strings or grids.","Always verify iteration order in Bottom-Up tables so dependencies are already solved."]$dsa$::jsonb,
  $dsa$["Guessing a greedy shortcut when choices depend on future tradeoffs (e.g. Coin Change).","Off-by-one table sizing (allocating n instead of n + 1 when dp[0] represents empty/zero)."]$dsa$::jsonb,
  $dsa${"python":"def coin_change(coins: list[int], amount: int) -> int:\n    dp = [amount + 1] * (amount + 1)\n    dp[0] = 0\n    for a in range(1, amount + 1):\n        for coin in coins:\n            if coin <= a:\n                dp[a] = min(dp[a], 1 + dp[a - coin])\n    return -1 if dp[amount] > amount else dp[amount]","typescript":"function coinChange(coins: number[], amount: number): number {\n  const dp = new Array<number>(amount + 1).fill(amount + 1);\n  dp[0] = 0;\n  for (let a = 1; a <= amount; a++) {\n    for (const coin of coins) {\n      if (coin <= a) {\n        dp[a] = Math.min(dp[a], 1 + dp[a - coin]);\n      }\n    }\n  }\n  return dp[amount] > amount ? -1 : dp[amount];\n}"}$dsa$::jsonb,
  'O(states · transitions)',
  'O(states) or O(1)',
  16,
  10
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'greedy-algorithms',
  'Greedy Algorithms & Interval Scheduling',
  'Recognize when sorting or maintaining a running local optimum yields a provably global optimum in O(n) or O(n log n).',
  'A greedy choice commits to the best immediate option without looking back—like throwing away negative cash flow in Kadane''s algorithm because starting at 0 is always better than starting in debt.',
  'Greedy algorithms make a locally optimal decision at each step. Unlike DP, they never reconsider past choices. Greedy shines on interval merging (sort by start/end time) and Kadane''s subarray scan, but always test a quick counterexample to make sure DP isn''t actually required.',
  $dsa$[{"title":"Sort intervals by boundary","detail":"Sorting intervals by start time brings overlapping ranges side-by-side so one linear scan merges them.","visual":"[1,3], [2,6], [8,10] -> [1, max(3,6)] = [1,6], [8,10]"},{"title":"Check Kadane's invariant","detail":"If currentSum < 0 before nums[i], keeping that prefix strictly hurts future sums—reset to nums[i]."}]$dsa$::jsonb,
  $dsa$["Always ask: could a local choice block a better global answer later? If yes, use DP.","Sorting by start or end time unlocks most interval problems.","Kadane's algorithm finds maximum subarray sum in O(n) time and O(1) space."]$dsa$::jsonb,
  $dsa$["Assuming Greedy works without checking edge-case counterexamples.","Mutating the original interval array or forgetting to handle empty input."]$dsa$::jsonb,
  $dsa${"python":"def merge_intervals(intervals: list[list[int]]) -> list[list[int]]:\n    intervals.sort(key=lambda x: x[0])\n    merged = [intervals[0]]\n    for start, end in intervals[1:]:\n        if start <= merged[-1][1]:\n            merged[-1][1] = max(merged[-1][1], end)\n        else:\n            merged.append([start, end])\n    return merged","typescript":"function mergeIntervals(intervals: number[][]): number[][] {\n  intervals.sort((a, b) => a[0] - b[0]);\n  const merged: number[][] = [intervals[0]];\n  for (let i = 1; i < intervals.length; i++) {\n    const [start, end] = intervals[i];\n    const last = merged[merged.length - 1];\n    if (start <= last[1]) {\n      last[1] = Math.max(last[1], end);\n    } else {\n      merged.push([start, end]);\n    }\n  }\n  return merged;\n}"}$dsa$::jsonb,
  'O(n) or O(n log n)',
  'O(1) to O(n)',
  17,
  8
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;

-- 3. Recommended LeetCode Questions
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'concatenation-of-array',
  1929,
  'Concatenation of Array',
  'easy',
  'https://leetcode.com/problems/concatenation-of-array/',
  'Array Indexing',
  1,
  10,
  'Your very first warm-up problem: builds comfort with array length, index offsets (i and i + n), and allocating a result array.',
  'Create an output array of size 2 * n, then copy nums[i] into both ans[i] and ans[i + n] in one loop.',
  'O(n)',
  'O(n)',
  ARRAY['array', 'simulation']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'running-sum-of-1d-array',
  1480,
  'Running Sum of 1d Array',
  'easy',
  'https://leetcode.com/problems/running-sum-of-1d-array/',
  'Prefix Sum Intro',
  2,
  15,
  'Introduces cumulative state across a single pass—the seed idea behind prefix sums used in harder subarray problems.',
  'Keep a single variable runningTotal. On each element, add it to runningTotal instead of re-summing from index 0 (which would be O(n²)).',
  'O(n)',
  'O(1) extra',
  ARRAY['array', 'prefix-sum']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  (select id from public.concepts where slug = 'big-o-notation'),
  'contains-duplicate',
  217,
  'Contains Duplicate',
  'easy',
  'https://leetcode.com/problems/contains-duplicate/',
  'Hash Set Membership',
  3,
  15,
  'Directly demonstrates why Big-O matters: comparing every pair takes O(n²) and times out, while a Set drops runtime to O(n).',
  'Maintain a Set of seen numbers. Before inserting num, check if it is already in the Set.',
  'O(n)',
  'O(n)',
  ARRAY['array', 'hash-table', 'sorting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  (select id from public.concepts where slug = 'big-o-notation'),
  'valid-anagram',
  242,
  'Valid Anagram',
  'easy',
  'https://leetcode.com/problems/valid-anagram/',
  'Frequency Counting',
  4,
  20,
  'Teaches comparing O(n log n) sorting against O(n) character frequency counting using a fixed 26-letter array or map.',
  'If s and t have different lengths, return false immediately. Otherwise increment counts for s and decrement counts for t.',
  'O(n)',
  'O(1) alphabet',
  ARRAY['string', 'hash-table', 'counting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'foundations'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'two-sum',
  1,
  'Two Sum',
  'easy',
  'https://leetcode.com/problems/two-sum/',
  'Complement Lookup',
  5,
  20,
  'The quintessential DSA milestone: turns a brute-force pair search into a single pass by storing previously seen values and indices.',
  'For each num at index i, compute needed = target - num. Check if needed is already in your value-to-index map before inserting num.',
  'O(n)',
  'O(n)',
  ARRAY['array', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'group-anagrams',
  49,
  'Group Anagrams',
  'medium',
  'https://leetcode.com/problems/group-anagrams/',
  'Canonical Key Hashing',
  6,
  25,
  'Builds directly on Valid Anagram by showing how to design a canonical Hash Map key so equivalent items automatically group together.',
  'Use a 26-length character count tuple (or sorted string) as the Hash Map key, and append each original word to that key''s list.',
  'O(n · k)',
  'O(n · k)',
  ARRAY['hash-table', 'string', 'sorting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'top-k-frequent-elements',
  347,
  'Top K Frequent Elements',
  'medium',
  'https://leetcode.com/problems/top-k-frequent-elements/',
  'Bucket Frequency Sort',
  7,
  30,
  'Combines Hash Map frequency counting with Bucket Sort (an array indexed by count) to achieve linear O(n) selection.',
  'Count each number''s frequency first. Since frequency can be at most nums.length, place numbers into buckets[freq] and read from highest bucket down.',
  'O(n)',
  'O(n)',
  ARRAY['hash-table', 'bucket-sort', 'heap']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'valid-palindrome',
  125,
  'Valid Palindrome',
  'easy',
  'https://leetcode.com/problems/valid-palindrome/',
  'Converging Two Pointers',
  8,
  20,
  'Cleanest introduction to left/right converging pointers in O(1) space without allocating a reversed copy of the string.',
  'Start left at 0 and right at n - 1. Skip non-alphanumeric characters on either side, then compare lowercase characters and move inward.',
  'O(n)',
  'O(1)',
  ARRAY['two-pointers', 'string']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'two-sum-ii-input-array-is-sorted',
  167,
  'Two Sum II - Input Array Is Sorted',
  'medium',
  'https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/',
  'Sorted Two Pointers',
  9,
  25,
  'Shows how sorted order eliminates the need for a Hash Map—letting you decide deterministically whether to move left or right.',
  'Compute sum = numbers[left] + numbers[right]. If sum < target, increment left to increase the sum; if sum > target, decrement right.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'two-pointers', 'binary-search']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  '3sum',
  15,
  '3Sum',
  'medium',
  'https://leetcode.com/problems/3sum/',
  'Sort + Two Pointers + Dedup',
  10,
  35,
  'Extends Two Sum II to triplets and teaches careful duplicate-skipping logic—a staple interview skill.',
  'Sort nums first. Fix index i (skipping duplicate nums[i]), then run Two Sum II with left = i + 1 and right = n - 1 for target -nums[i].',
  'O(n²)',
  'O(1) extra',
  ARRAY['array', 'two-pointers', 'sorting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'container-with-most-water',
  11,
  'Container With Most Water',
  'medium',
  'https://leetcode.com/problems/container-with-most-water/',
  'Greedy Shrinking Window',
  11,
  25,
  'Teaches proving why discarding the shorter pointer is always safe when maximizing area across two boundaries.',
  'Area is limited by min(height[left], height[right]) * (right - left). Moving the taller pointer inward can never increase area, so always move the shorter one.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'two-pointers', 'greedy']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing-two-pointers'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'trapping-rain-water',
  42,
  'Trapping Rain Water',
  'hard',
  'https://leetcode.com/problems/trapping-rain-water/',
  'Two-Pointer Prefix Bounds',
  12,
  40,
  'A classic Hard milestone that ties together prefix/suffix max intuition with an elegant O(1)-space converging pointer invariant.',
  'Water above index i depends on min(maxLeft, maxRight) - height[i]. Maintain leftMax and rightMax and advance whichever side has the smaller max.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'two-pointers', 'monotonic-stack']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'best-time-to-buy-and-sell-stock',
  121,
  'Best Time to Buy and Sell Stock',
  'easy',
  'https://leetcode.com/problems/best-time-to-buy-and-sell-stock/',
  'Dynamic Buy-Sell Window',
  13,
  20,
  'Gentle bridge into Sliding Window: you track a left ''buy'' pointer and advance it whenever you discover a cheaper day.',
  'Track minPrice seen so far (or left pointer). At each price, compute profit = price - minPrice and update bestProfit.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'sliding-window']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'longest-substring-without-repeating-characters',
  3,
  'Longest Substring Without Repeating Characters',
  'medium',
  'https://leetcode.com/problems/longest-substring-without-repeating-characters/',
  'Variable Sliding Window',
  14,
  30,
  'The canonical variable-size sliding window problem: expand right to explore, shrink left until the window invariant holds again.',
  'Use a Set (or last-seen index map) for characters inside [left..right]. While s[right] is in the window, remove s[left] and advance left.',
  'O(n)',
  'O(min(n, m))',
  ARRAY['hash-table', 'string', 'sliding-window']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'longest-repeating-character-replacement',
  424,
  'Longest Repeating Character Replacement',
  'medium',
  'https://leetcode.com/problems/longest-repeating-character-replacement/',
  'Window Frequency Invariant',
  15,
  35,
  'Deepens Sliding Window mastery by checking validity via (windowLength - maxCharFrequency <= k).',
  'You only need to replace characters other than the most frequent character in the current window. If (right - left + 1) - maxFreq > k, shrink left.',
  'O(n)',
  'O(1) alphabet',
  ARRAY['string', 'sliding-window', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'minimum-window-substring',
  76,
  'Minimum Window Substring',
  'hard',
  'https://leetcode.com/problems/minimum-window-substring/',
  'Shrink-to-Minimum Window',
  16,
  45,
  'Capstone Sliding Window problem: once all required characters are matched, shrink left aggressively to record the tightest valid window.',
  'Track need[char] counts and how many distinct characters have met their required count (have === needTotal). Shrink while have === needTotal.',
  'O(n + m)',
  'O(m)',
  ARRAY['hash-table', 'string', 'sliding-window']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'valid-parentheses',
  20,
  'Valid Parentheses',
  'easy',
  'https://leetcode.com/problems/valid-parentheses/',
  'Matching Stack',
  17,
  20,
  'The foundational LIFO Stack problem: proves why the most recently opened bracket must always be the first one closed.',
  'Push opening brackets onto the stack. On a closing bracket, verify the stack is non-empty and its top matches the expected opener.',
  'O(n)',
  'O(n)',
  ARRAY['string', 'stack']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'min-stack',
  155,
  'Min Stack',
  'medium',
  'https://leetcode.com/problems/min-stack/',
  'Augmented Stack State',
  18,
  25,
  'Shows how pairing each pushed element with the running minimum up to that depth gives O(1) getMin() alongside push/pop.',
  'Store pairs (val, minSoFar) or maintain a parallel minStack that pushes min(val, currentMin) on every push.',
  'O(1) per op',
  'O(n)',
  ARRAY['stack', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sliding-window-stack'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'daily-temperatures',
  739,
  'Daily Temperatures',
  'medium',
  'https://leetcode.com/problems/daily-temperatures/',
  'Monotonic Decreasing Stack',
  19,
  30,
  'Gateway to Monotonic Stacks: stores unresolved indices in decreasing order until a warmer day resolves multiple past days at once.',
  'Push day indices onto the stack. Before pushing day i, pop any index prev whose temperature is strictly less than temperatures[i] and set ans[prev] = i - prev.',
  'O(n)',
  'O(n)',
  ARRAY['array', 'stack', 'monotonic-stack']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'binary-search',
  704,
  'Binary Search',
  'easy',
  'https://leetcode.com/problems/binary-search/',
  'Classic Binary Search',
  20,
  15,
  'Lock in off-by-one-free Binary Search template mechanics (left <= right, mid = left + floor((right - left)/2)) before tackling variations.',
  'Keep inclusive bounds [left, right]. If nums[mid] === target return mid; if nums[mid] < target set left = mid + 1; else right = mid - 1.',
  'O(log n)',
  'O(1)',
  ARRAY['array', 'binary-search']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'search-in-rotated-sorted-array',
  33,
  'Search in Rotated Sorted Array',
  'medium',
  'https://leetcode.com/problems/search-in-rotated-sorted-array/',
  'Modified Binary Search',
  21,
  35,
  'Teaches the key insight of rotated arrays: at least one half around mid is always strictly sorted, so you can check if target lies inside it.',
  'Check if nums[left] <= nums[mid] (left half is sorted). If target falls in [nums[left], nums[mid]], search left; otherwise search right.',
  'O(log n)',
  'O(1)',
  ARRAY['array', 'binary-search']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'koko-eating-bananas',
  875,
  'Koko Eating Bananas',
  'medium',
  'https://leetcode.com/problems/koko-eating-bananas/',
  'Binary Search on Answer Space',
  22,
  35,
  'Unlocks one of the most useful patterns: binary searching over a monotonic range of possible answers rather than array indices.',
  'Speed k ranges from 1 to max(piles). Write a helper canFinish(k) computing total ceil(pile / k) hours, then find the smallest k where hours <= h.',
  'O(n log maxPile)',
  'O(1)',
  ARRAY['array', 'binary-search']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'reverse-linked-list',
  206,
  'Reverse Linked List',
  'easy',
  'https://leetcode.com/problems/reverse-linked-list/',
  'In-Place Pointer Rewiring',
  23,
  20,
  'Essential linked list muscle memory: saving next before reversing curr.next = prev so you never lose the rest of the chain.',
  'Use prev = null and curr = head. Inside the loop: save nextTemp = curr.next, point curr.next = prev, advance prev = curr and curr = nextTemp.',
  'O(n)',
  'O(1)',
  ARRAY['linked-list', 'recursion']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'merge-two-sorted-lists',
  21,
  'Merge Two Sorted Lists',
  'easy',
  'https://leetcode.com/problems/merge-two-sorted-lists/',
  'Dummy Head Stitching',
  24,
  20,
  'Introduces the sentinel dummy node pattern, eliminating special-case edge checks for empty lists or changing the head.',
  'Create dummy = new ListNode(0) and tail = dummy. Attach whichever node (l1 or l2) is smaller to tail.next, advance, and return dummy.next.',
  'O(n + m)',
  'O(1)',
  ARRAY['linked-list', 'recursion']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'linked-list-cycle',
  141,
  'Linked List Cycle',
  'easy',
  'https://leetcode.com/problems/linked-list-cycle/',
  'Floyd''s Fast & Slow Pointers',
  25,
  20,
  'Introduces Floyd''s Tortoise and Hare algorithm—detecting cycles in O(1) space without storing visited nodes.',
  'Move slow by 1 step and fast by 2 steps. If fast reaches null, there is no cycle; if slow === fast, a cycle exists.',
  'O(n)',
  'O(1)',
  ARRAY['linked-list', 'two-pointers']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search-linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'reorder-list',
  143,
  'Reorder List',
  'medium',
  'https://leetcode.com/problems/reorder-list/',
  'Midpoint + Reverse + Interleave',
  26,
  35,
  'Combines the previous three Linked List skills in one problem: find middle (fast/slow), reverse second half, and merge alternating nodes.',
  'Find the middle with slow/fast pointers, split and reverse the second half, then weave first and reversed-second heads node by node.',
  'O(n)',
  'O(1)',
  ARRAY['linked-list', 'two-pointers']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  (select id from public.concepts where slug = 'recursion-and-call-stack'),
  'invert-binary-tree',
  226,
  'Invert Binary Tree',
  'easy',
  'https://leetcode.com/problems/invert-binary-tree/',
  'Recursive Tree Transform',
  27,
  15,
  'Cleanest first tree recursion: handles the base case (null) and delegates left/right swaps identically to each subtree.',
  'If root is null, return null. Swap root.left and root.right, recursively invert both children, and return root.',
  'O(n)',
  'O(h)',
  ARRAY['tree', 'dfs', 'bfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'maximum-depth-of-binary-tree',
  104,
  'Maximum Depth of Binary Tree',
  'easy',
  'https://leetcode.com/problems/maximum-depth-of-binary-tree/',
  'Bottom-Up Tree DFS',
  28,
  15,
  'Teaches returning computed results up from leaf nodes (1 + max(leftDepth, rightDepth)), the core of post-order tree DP.',
  'Base case: empty node has depth 0. Otherwise depth = 1 + Math.max(maxDepth(root.left), maxDepth(root.right)).',
  'O(n)',
  'O(h)',
  ARRAY['tree', 'dfs', 'bfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'binary-tree-level-order-traversal',
  102,
  'Binary Tree Level Order Traversal',
  'medium',
  'https://leetcode.com/problems/binary-tree-level-order-traversal/',
  'Queue BFS by Level',
  29,
  25,
  'Establishes the exact FIFO Queue template for Breadth-First Search by snapshotting queue.length at the start of each level.',
  'While queue is non-empty, capture levelSize = queue.length, loop levelSize times to collect values and enqueue non-null children.',
  'O(n)',
  'O(n)',
  ARRAY['tree', 'bfs', 'queue']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'validate-binary-search-tree',
  98,
  'Validate Binary Search Tree',
  'medium',
  'https://leetcode.com/problems/validate-binary-search-tree/',
  'Top-Down Range Bounds',
  30,
  30,
  'Breaks the common beginner trap of only checking immediate children—every node must obey inherited (min, max) ancestor bounds.',
  'Pass allowable (low, high) bounds down recursion: going left tightens high to node.val; going right tightens low to node.val.',
  'O(n)',
  'O(h)',
  ARRAY['tree', 'bst', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'lowest-common-ancestor-of-a-binary-search-tree',
  235,
  'Lowest Common Ancestor of a Binary Search Tree',
  'medium',
  'https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/',
  'BST Split Point',
  31,
  20,
  'Demonstrates using BST ordering to guide search in O(h) time and O(1) iterative space: the LCA is where p and q diverge.',
  'If both p.val and q.val are smaller than curr.val, walk left; if both are larger, walk right; otherwise curr is the split point (LCA).',
  'O(h)',
  'O(1)',
  ARRAY['tree', 'bst']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees-and-bst'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'kth-smallest-element-in-a-bst',
  230,
  'Kth Smallest Element in a BST',
  'medium',
  'https://leetcode.com/problems/kth-smallest-element-in-a-bst/',
  'BST In-Order Traversal',
  32,
  25,
  'Cements the golden rule of BSTs: an in-order traversal (Left → Node → Right) always visits values in strictly sorted ascending order.',
  'Perform an iterative stack or recursive in-order traversal and decrement k on each visited node; when k reaches 0, return node.val.',
  'O(h + k)',
  'O(h)',
  ARRAY['tree', 'bst', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'kth-largest-element-in-a-stream',
  703,
  'Kth Largest Element in a Stream',
  'easy',
  'https://leetcode.com/problems/kth-largest-element-in-a-stream/',
  'Size-K Min Heap',
  33,
  25,
  'Reveals the classic heap paradox: to find the Kth LARGEST item efficiently, keep a MIN-heap of size k so the Kth largest sits right on top.',
  'Maintain a Min Heap capped at size k. Whenever size > k, pop the smallest element; the top of the heap is always the Kth largest.',
  'O(log k) per add',
  'O(k)',
  ARRAY['heap', 'design', 'data-stream']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'kth-largest-element-in-an-array',
  215,
  'Kth Largest Element in an Array',
  'medium',
  'https://leetcode.com/problems/kth-largest-element-in-an-array/',
  'Top-K Priority Queue',
  34,
  25,
  'Applies the size-k Min Heap pattern to static arrays in O(n log k) time without sorting the entire input.',
  'Push elements into a size-k Min Heap, popping whenever size exceeds k. Compare with Quickselect as a stretch follow-up.',
  'O(n log k)',
  'O(k)',
  ARRAY['array', 'heap', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'merge-k-sorted-lists',
  23,
  'Merge k Sorted Lists',
  'hard',
  'https://leetcode.com/problems/merge-k-sorted-lists/',
  'K-Way Heap Merge',
  35,
  40,
  'Unites Linked Lists and Priority Queues into a signature Hard problem: always pull the globally smallest frontier node in O(log k).',
  'Push the head of each non-empty list into a Min Heap keyed by node.val. Pop the smallest, attach to result, and push popped.next if non-null.',
  'O(N log k)',
  'O(k)',
  ARRAY['linked-list', 'heap', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'subsets',
  78,
  'Subsets',
  'medium',
  'https://leetcode.com/problems/subsets/',
  'Include/Exclude Backtracking',
  36,
  25,
  'The purest Backtracking template: teaches drawing the binary decision tree (pick vs skip) and cloning path snapshots cleanly.',
  'At index i, either push nums[i] and recurse to i + 1, then pop nums[i] and recurse to i + 1 (or loop j from start to n - 1).',
  'O(n · 2ⁿ)',
  'O(n)',
  ARRAY['array', 'backtracking', 'recursion']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'combination-sum',
  39,
  'Combination Sum',
  'medium',
  'https://leetcode.com/problems/combination-sum/',
  'Unbounded Candidate Search',
  37,
  30,
  'Teaches pruning dead branches early and reusing the current candidate index without generating duplicate orderings.',
  'Pass start index i so you never look backward. When choosing candidates[j], recurse with j (allowing reuse) and remaining = target - candidates[j].',
  'O(2^(T/M))',
  'O(T/M)',
  ARRAY['array', 'backtracking']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'permutations',
  46,
  'Permutations',
  'medium',
  'https://leetcode.com/problems/permutations/',
  'Used-Tracking Permutations',
  38,
  25,
  'Contrasts combinations (order doesn''t matter) with permutations (order matters) by tracking a boolean used[] array across choices.',
  'At each step loop over all numbers; if !used[i], mark used[i] = true, append nums[i], recurse, then undo both.',
  'O(n · n!)',
  'O(n)',
  ARRAY['array', 'backtracking']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'number-of-islands',
  200,
  'Number of Islands',
  'medium',
  'https://leetcode.com/problems/number-of-islands/',
  'Grid Connected Components',
  39,
  25,
  'Most accessible Graph entry point: treats a 2D matrix as an implicit 4-directional graph and marks visited land to count components.',
  'Scan every cell. When you hit ''1'', increment islandCount and launch DFS/BFS to flood-fill all connected ''1''s into ''0'' (or a visited set).',
  'O(R · C)',
  'O(R · C)',
  ARRAY['grid', 'dfs', 'bfs', 'graph']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'clone-graph',
  133,
  'Clone Graph',
  'medium',
  'https://leetcode.com/problems/clone-graph/',
  'Visited Clone Map',
  40,
  30,
  'Teaches cycle-safe graph traversal on arbitrary pointer graphs by mapping originalNode → clonedNode before recursing.',
  'Maintain a Map<Node, Node> from original to clone. If node is already in the map, return map.get(node) immediately to break cycles.',
  'O(V + E)',
  'O(V)',
  ARRAY['graph', 'dfs', 'bfs', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'rotting-oranges',
  994,
  'Rotting Oranges',
  'medium',
  'https://leetcode.com/problems/rotting-oranges/',
  'Multi-Source BFS',
  41,
  30,
  'Shows why BFS shines for simultaneous spreading and minimum elapsed time when you enqueue ALL starting sources at minute 0.',
  'Count fresh oranges and push every initial rotten orange (2) into the queue together. Run level-by-level BFS, incrementing minutes per wave.',
  'O(R · C)',
  'O(R · C)',
  ARRAY['grid', 'bfs', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'topological-sort-and-union-find'),
  'course-schedule',
  207,
  'Course Schedule',
  'medium',
  'https://leetcode.com/problems/course-schedule/',
  'Kahn''s Topological Sort',
  42,
  35,
  'Essential directed-graph skill: detect dependency cycles using in-degree counts (Kahn''s BFS) or 3-color DFS state tracking.',
  'Build an adjacency list and indegree[] array. Enqueue all courses with indegree 0, pop them, decrement neighbors'' indegree, and count processed courses.',
  'O(V + E)',
  'O(V + E)',
  ARRAY['graph', 'topological-sort', 'bfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'topological-sort-and-union-find'),
  'network-delay-time',
  743,
  'Network Delay Time',
  'medium',
  'https://leetcode.com/problems/network-delay-time/',
  'Dijkstra''s Shortest Path',
  43,
  40,
  'Cleanest weighted-graph problem to learn Dijkstra''s algorithm with a Min Heap: shortest unweighted BFS generalized to positive edge weights.',
  'Push [0, k] into a Min Heap keyed by cumulative time. Pop the smallest (time, node); if already finalized, skip; otherwise relax outgoing edges.',
  'O(E log V)',
  'O(V + E)',
  ARRAY['graph', 'shortest-path', 'heap', 'dijkstra']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'word-ladder',
  127,
  'Word Ladder',
  'hard',
  'https://leetcode.com/problems/word-ladder/',
  'Implicit State-Space BFS',
  44,
  45,
  'A rewarding Hard BFS capstone: vertices are words and edges are single-letter edits, showing BFS finds shortest paths in abstract state spaces.',
  'Put wordList in a Set. From each dequeued word, try replacing each position with ''a''..''z''; if the new word is in the Set, enqueue and delete it.',
  'O(N · L²)',
  'O(N · L)',
  ARRAY['bfs', 'hash-table', 'string']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'climbing-stairs',
  70,
  'Climbing Stairs',
  'easy',
  'https://leetcode.com/problems/climbing-stairs/',
  '1D DP Recurrence',
  45,
  15,
  'Your first Dynamic Programming step: turns exponential recursion into linear time by recognizing ways[i] = ways[i-1] + ways[i-2].',
  'To land on step i, you came from step i - 1 or i - 2. Track just the last two counts in O(1) space.',
  'O(n)',
  'O(1)',
  ARRAY['dynamic-programming', 'memoization']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'house-robber',
  198,
  'House Robber',
  'medium',
  'https://leetcode.com/problems/house-robber/',
  'Include/Skip 1D DP',
  46,
  25,
  'Teaches the quintessential DP decision transition: dp[i] = max(dp[i-1], nums[i] + dp[i-2]).',
  'At house i you either skip it (keep best up to i - 1) or rob it (add nums[i] to best up to i - 2).',
  'O(n)',
  'O(1)',
  ARRAY['array', 'dynamic-programming']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'coin-change',
  322,
  'Coin Change',
  'medium',
  'https://leetcode.com/problems/coin-change/',
  'Unbounded Knapsack DP',
  47,
  35,
  'Demonstrates why Greedy fails on arbitrary coin sets (e.g., [1,3,4] for 6) and why bottom-up DP over amount 0..target finds the true optimum.',
  'Initialize dp[0..amount] to Infinity with dp[0] = 0. For each sub-amount a from 1 to amount, try each coin <= a: dp[a] = min(dp[a], 1 + dp[a - coin]).',
  'O(amount · coins)',
  'O(amount)',
  ARRAY['dynamic-programming', 'bfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'longest-common-subsequence',
  1143,
  'Longest Common Subsequence',
  'medium',
  'https://leetcode.com/problems/longest-common-subsequence/',
  '2D Grid DP',
  48,
  35,
  'Classic 2D DP table foundation covering string comparison, alignment, and edit-distance style problems.',
  'Let dp[i][j] be the LCS of text1[0..i-1] and text2[0..j-1]. If chars match, 1 + dp[i-1][j-1]; else max(dp[i-1][j], dp[i][j-1]).',
  'O(m · n)',
  'O(m · n)',
  ARRAY['string', 'dynamic-programming']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'maximum-subarray',
  53,
  'Maximum Subarray',
  'medium',
  'https://leetcode.com/problems/maximum-subarray/',
  'Kadane''s Greedy/DP',
  49,
  25,
  'Kadane''s algorithm bridges Greedy and DP: if the running prefix sum goes negative, discard it and start fresh at the current element.',
  'Maintain currentSum = max(num, currentSum + num) and update maxSum = max(maxSum, currentSum) on every element.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'greedy', 'dynamic-programming']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'merge-intervals',
  56,
  'Merge Intervals',
  'medium',
  'https://leetcode.com/problems/merge-intervals/',
  'Sorted Interval Sweep',
  50,
  25,
  'Essential Greedy scheduling skill: sorting intervals by start time lets you merge overlaps in one linear sweep.',
  'Sort intervals by start time. Compare each interval''s start with the last merged interval''s end: if start <= lastEnd, extend lastEnd = max(lastEnd, end).',
  'O(n log n)',
  'O(n)',
  ARRAY['array', 'sorting', 'intervals']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;

commit;

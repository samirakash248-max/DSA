-- DSA Path: 19-Topic Structured Roadmap Seed Migration
-- Seeds 19 topics, 26 concepts, and 72 recommended LeetCode questions.

begin;

-- Temporarily offset order_index to allow idempotent re-ordering without unique violations
update public.questions set order_index = order_index + 10000 where order_index < 10000;
update public.concepts set order_index = order_index + 10000 where order_index < 10000;
update public.roadmap_stages set order_index = order_index + 10000 where order_index < 10000;

-- 1. Roadmap Topics (19 structured nodes)
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('fundamentals', 'Fundamentals', 'Complexity analysis and recursive thinking before coding', 'Start here to understand how algorithms scale using Big-O time and space complexity, and build confidence tracing simple recursive call stacks.', 'Phase 1: Foundations', ARRAY['Time complexity', 'Space complexity', 'Big O', 'Recursion basics']::text[], ARRAY[]::text[], 1, 3, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('arrays', 'Arrays', 'Linear scans, prefix sums, two pointers, and sliding windows', 'Master contiguous memory operations and turn O(n²) brute-force array loops into O(n) single passes using prefix sums, converging pointers, and sliding windows.', 'Phase 1: Foundations', ARRAY['Traversal', 'Prefix sums', 'Two pointers', 'Sliding window']::text[], ARRAY['fundamentals']::text[], 2, 6, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('strings', 'Strings', 'Character frequency counting, palindromes, and anagrams', 'Apply array scanning and character counting patterns to text processing, palindromic symmetry checks, anagram signatures, and substring windows.', 'Phase 1: Foundations', ARRAY['Frequency counting', 'Palindromes', 'Anagrams']::text[], ARRAY['arrays']::text[], 3, 4, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('hashing', 'Hashing', 'O(1) lookups with hash maps, hash sets, and frequency maps', 'Trade space for speed using Hash Sets for membership tests and Hash Maps for complement lookups, frequency counting, and grouping.', 'Phase 1: Foundations', ARRAY['Hash maps', 'Hash sets', 'Frequency maps']::text[], ARRAY['arrays']::text[], 4, 4, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('sorting', 'Sorting', 'Compare quadratic sorts with divide-and-conquer O(n log n) sorts', 'Learn how sorting enables fast searching and interval sweeps, and understand how Merge Sort, Quicksort, and in-place partitioning work under the hood.', 'Phase 2: Linear Structures & Search', ARRAY['Basic sorting', 'Merge sort', 'Quicksort']::text[], ARRAY['fundamentals']::text[], 5, 4, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('binary-search', 'Binary Search', 'Logarithmic search, boundary finding, and searching answer spaces', 'Halve sorted arrays and monotonic feasibility spaces cleanly without off-by-one bugs—finding exact matches, lower/upper boundaries, and optimal capacities.', 'Phase 2: Linear Structures & Search', ARRAY['Standard search', 'Boundaries', 'Binary search on answers']::text[], ARRAY['sorting', 'arrays']::text[], 6, 5, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('linked-lists', 'Linked Lists', 'Pointer rewiring, cycle detection, and merging sorted nodes', 'Manipulate singly linked nodes safely with dummy sentinel nodes, in-place reversal, Floyd''s fast/slow pointers, and sorted list merging.', 'Phase 2: Linear Structures & Search', ARRAY['Singly linked lists', 'Reversal', 'Fast and slow pointers', 'Merging']::text[], ARRAY['arrays']::text[], 7, 5, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('stacks', 'Stacks', 'LIFO state matching and O(n) monotonic stack patterns', 'Use Last-In-First-Out stacks for nested bracket validation, augmented min-tracking, and Monotonic Stacks for next-greater-element problems.', 'Phase 2: Linear Structures & Search', ARRAY['Parentheses', 'Monotonic stacks']::text[], ARRAY['arrays']::text[], 8, 4, 'beginner')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('queues', 'Queues', 'FIFO buffers, double-ended deques, and monotonic queues', 'Process streaming windows with FIFO queues and double-ended deques, and master Monotonic Queues for O(n) sliding window extrema.', 'Phase 2: Linear Structures & Search', ARRAY['Deque', 'Monotonic queues']::text[], ARRAY['stacks']::text[], 9, 4, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('recursion-backtracking', 'Recursion and Backtracking', 'Systematically explore decision trees for exhaustive search', 'Master the Choose-Explore-Unchoose pattern to generate subsets, permutations, and combinations while pruning invalid branches cleanly.', 'Phase 3: Trees & Recursive Search', ARRAY['Subsets', 'Permutations', 'Combinations']::text[], ARRAY['fundamentals', 'arrays']::text[], 10, 6, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('trees', 'Trees', 'Binary tree DFS/BFS traversals, BST invariants, depth, and diameter', 'Apply recursive DFS and queue-based BFS to hierarchical trees, compute depths and diameters bottom-up, and leverage Binary Search Tree ordering.', 'Phase 3: Trees & Recursive Search', ARRAY['Binary trees', 'Traversals', 'BST', 'Depth', 'Diameter']::text[], ARRAY['recursion-backtracking', 'queues']::text[], 11, 7, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('heaps', 'Heaps', 'Priority queues for streaming Top-K and K-way merge problems', 'Use Min Heaps and Max Heaps to maintain dynamic extrema in O(log n) per operation, solve Top-K selections, and merge K sorted streams.', 'Phase 3: Trees & Recursive Search', ARRAY['Priority queues', 'Top K problems']::text[], ARRAY['trees']::text[], 12, 5, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('graphs', 'Graphs', 'Traversals, cycle checks, topological sort, and shortest paths', 'Model grids and networks with adjacency lists, traverse safely with BFS/DFS, order dependencies via Kahn''s Topological Sort, and run Dijkstra''s shortest path.', 'Phase 4: Graphs, Greedy & DP', ARRAY['BFS', 'DFS', 'Cycle detection', 'Topological sorting', 'Shortest paths']::text[], ARRAY['trees', 'queues']::text[], 13, 8, 'advanced')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('disjoint-set-union', 'Disjoint Set Union', 'Near-constant-time dynamic connectivity with Union and Find', 'Track connected components and detect undirected cycles efficiently using Union-Find with path compression and union by rank/size.', 'Phase 4: Graphs, Greedy & DP', ARRAY['Union and find', 'Path compression', 'Union by rank']::text[], ARRAY['graphs']::text[], 14, 4, 'advanced')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('greedy-algorithms', 'Greedy Algorithms', 'Provably optimal local decisions and interval scheduling', 'Identify when sorting or maintaining a running local optimum yields a global optimum—covering Kadane''s scan, jump reachability, and interval merging.', 'Phase 4: Graphs, Greedy & DP', ARRAY['Interval scheduling', 'Greedy choices']::text[], ARRAY['sorting']::text[], 15, 5, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('dynamic-programming', 'Dynamic Programming', 'State transitions from memoization to 1D, 2D, knapsack, and LCS', 'Turn exponential recursion into polynomial-time tables by identifying overlapping subproblems across 1D recurrences, 0/1 Knapsack, and 2D subsequence alignment.', 'Phase 4: Graphs, Greedy & DP', ARRAY['Memoization', 'Tabulation', '1D DP', '2D DP', 'Knapsack', 'Subsequences']::text[], ARRAY['recursion-backtracking']::text[], 16, 10, 'advanced')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('tries', 'Tries', 'Prefix trees for fast dictionary lookup, autocomplete, and wildcards', 'Store shared string prefixes in compact character trees to insert, search, and match prefix queries in O(word length) time.', 'Phase 5: Specialized & Advanced', ARRAY['Prefix trees', 'Insert & search', 'Wildcard DFS']::text[], ARRAY['trees', 'strings']::text[], 17, 4, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('bit-manipulation', 'Bit Manipulation', 'Bitwise masks, XOR cancellation tricks, and bit counting', 'Operate directly on binary representations using AND, OR, XOR, and bit shifts for O(1)-space parity tricks, subset masks, and bit counts.', 'Phase 5: Specialized & Advanced', ARRAY['Bitwise operators', 'XOR patterns', 'Bitmasks']::text[], ARRAY['fundamentals']::text[], 18, 4, 'intermediate')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;
insert into public.roadmap_stages (slug, title, subtitle, description, phase, subtopics, prerequisite_slugs, order_index, estimated_hours, difficulty_band)
values ('advanced-topics', 'Advanced Topics', 'Range query trees and weighted network optimization', 'Tackle competitive-programming and senior interview extensions: Segment Trees and Fenwick Trees (BIT) for mutable range queries, plus MST and Bellman-Ford.', 'Phase 5: Specialized & Advanced', ARRAY['Segment trees', 'Fenwick trees', 'Advanced graph algorithms']::text[], ARRAY['trees', 'graphs', 'dynamic-programming']::text[], 19, 8, 'advanced')
on conflict (slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  phase = excluded.phase,
  subtopics = excluded.subtopics,
  prerequisite_slugs = excluded.prerequisite_slugs,
  order_index = excluded.order_index,
  estimated_hours = excluded.estimated_hours,
  difficulty_band = excluded.difficulty_band;

-- Link primary prerequisite_stage_id (first prerequisite in prerequisiteSlugs)
update public.roadmap_stages
set prerequisite_stage_id = null
where slug = 'fundamentals';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals')
where slug = 'arrays';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays')
where slug = 'strings';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays')
where slug = 'hashing';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals')
where slug = 'sorting';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'sorting')
where slug = 'binary-search';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays')
where slug = 'linked-lists';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays')
where slug = 'stacks';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'stacks')
where slug = 'queues';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals')
where slug = 'recursion-backtracking';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'recursion-backtracking')
where slug = 'trees';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees')
where slug = 'heaps';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees')
where slug = 'graphs';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'graphs')
where slug = 'disjoint-set-union';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'sorting')
where slug = 'greedy-algorithms';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'recursion-backtracking')
where slug = 'dynamic-programming';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees')
where slug = 'tries';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals')
where slug = 'bit-manipulation';
update public.roadmap_stages
set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees')
where slug = 'advanced-topics';

-- 2. Concepts Library
insert into public.concepts (
  stage_id, slug, title, summary, intuition, overview,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  'big-o-notation',
  'Big-O Time & Space Complexity',
  'Measure how runtime and extra memory grow as input size n scales, before writing code.',
  'Think of Big-O as the growth curve shape, not exact wall-clock seconds. Doubling n doubles O(n) work, barely changes O(log n) work, and quadruples O(n²) work.',
  'Big-O notation captures worst-case asymptotic bounds for time (operations executed) and space (auxiliary memory allocated). Reading input constraints first—such as n <= 10^5—tells you immediately whether an O(n²) nested loop will Time Limit Exceed (TLE) and whether O(n) or O(n log n) is required.',
  $dsa$[{"title":"Read constraints to infer target Big-O","detail":"Modern judge platforms run ~10^7–10^8 simple operations per second. At n = 10^5, O(n²) does 10^10 operations (TLE), while O(n log n) does ~1.7×10^6 (passes easily).","visual":"n = 10^5  =>  O(1): 1 | O(log n): 17 | O(n): 10^5 | O(n^2): 10^10 (TLE)"},{"title":"Drop constant factors and lower terms","detail":"Two sequential O(n) loops perform 2n steps, which simplifies to O(n). Nested dependent loops over n elements multiply to O(n²)."},{"title":"Count auxiliary space including recursion frames","detail":"Extra hash maps, arrays, and the implicit recursion call stack all count toward auxiliary space complexity."}]$dsa$::jsonb,
  $dsa$["O(1): array index read, hash table lookup.","O(log n): binary search halving the search space each step.","O(n): single scan with prefix sums, two pointers, or hashing.","O(n log n): Merge Sort, Quicksort average case, or sorting before sweeping."]$dsa$::jsonb,
  $dsa$["Calling array.includes() or slicing inside a loop adds a hidden O(n) factor.","Assuming O(1) space while writing a recursive function with O(n) stack depth."]$dsa$::jsonb,
  $dsa${"python":"def has_duplicate_fast(nums: list[int]) -> bool:\n    seen: set[int] = set()\n    for num in nums:  # O(n) time, O(n) auxiliary space\n        if num in seen:\n            return True\n        seen.add(num)\n    return False","typescript":"function hasDuplicateFast(nums: number[]): boolean {\n  const seen = new Set<number>();\n  for (const num of nums) {\n    if (seen.has(num)) return true; // O(1) average lookup\n    seen.add(num);\n  }\n  return false;\n}"}$dsa$::jsonb,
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
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  'recursion-and-call-stack',
  'Recursion Basics & The Call Stack',
  'Break problems into smaller identical subproblems using a clear base case and call-stack unwinding.',
  'Recursion is delegating to an assistant: solve the tiniest base case yourself (n <= 1), trust that solve(smaller) works accurately, and combine its return value.',
  'Each recursive invocation pushes a stack frame holding parameters and return address onto the call stack. Without a reachable base case, frames accumulate until a stack overflow occurs. Mastering simple linear recursion first makes trees, backtracking, and memoized DP effortless later.',
  $dsa$[{"title":"Write the base case first","detail":"Handle empty inputs, 0, or 1 before recursing so every branch terminates cleanly.","visual":"fib(3) -> fib(2) + fib(1) -> (fib(1)+fib(0)) + 1 -> 2"},{"title":"Ensure every call moves strictly toward the base case","detail":"Pass n - 1, left + 1, or child node pointers so problem size shrinks on every recursive step."}]$dsa$::jsonb,
  $dsa$["Every recursive call adds O(depth) memory on the call stack.","Naive branching recursion like fib(n-1) + fib(n-2) takes O(2ⁿ) unless memoized.","Base cases stop infinite recursion."]$dsa$::jsonb,
  $dsa$["Missing or unreachable base cases.","Recomputing identical subproblems repeatedly without caching (solved later by DP)."]$dsa$::jsonb,
  $dsa${"python":"def fib_iterative(n: int) -> int:\n    if n <= 1:\n        return n\n    prev, curr = 0, 1\n    for _ in range(2, n + 1):\n        prev, curr = curr, prev + curr\n    return curr","typescript":"function fibRecursive(n: number, memo = new Map<number, number>()): number {\n  if (n <= 1) return n;\n  if (memo.has(n)) return memo.get(n)!;\n  const val = fibRecursive(n - 1, memo) + fibRecursive(n - 2, memo);\n  memo.set(n, val);\n  return val;\n}"}$dsa$::jsonb,
  'O(n) linear / O(2ⁿ) branching',
  'O(depth)',
  2,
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  'arrays-and-memory',
  'Arrays, Traversal & Prefix Sums',
  'Use contiguous O(1) indexing and precomputed running sums to answer range totals instantaneously.',
  'If you know the cumulative rainfall from day 1 through day 10 and from day 1 through day 4, subtracting the two gives rainfall for days 5–10 in a single subtraction.',
  'Arrays store values in contiguous memory, giving O(1) random access by index and O(1) amortized end appends. Prefix sums build a running total array prefix[i] = sum(nums[0..i-1]) in O(n) so any subarray sum(l..r) evaluates in O(1) via prefix[r + 1] - prefix[l].',
  $dsa$[{"title":"Build cumulative prefix state in one pass","detail":"Accumulate runningSum += nums[i] instead of starting an inner sum loop on every index.","visual":"nums:   [ 2,  4,  1,  5 ]\nprefix: [ 2,  6,  7, 12 ]  -> sum(1..3) = 12 - 2 = 10"},{"title":"Preallocate or write in-place when safe","detail":"Avoid shift()/unshift() at index 0 inside loops because shifting every remaining item costs O(n)."}]$dsa$::jsonb,
  $dsa$["Random index lookup is O(1); front insertion/deletion is O(n).","Prefix sums convert repeated O(n) range sum queries into O(1) lookups."]$dsa$::jsonb,
  $dsa$["Slicing arrays inside a loop creates hidden O(n²) work.","Off-by-one boundary bugs on prefix[r + 1] - prefix[l]."]$dsa$::jsonb,
  $dsa${"python":"def running_sum(nums: list[int]) -> list[int]:\n    res: list[int] = []\n    total = 0\n    for num in nums:\n        total += num\n        res.append(total)\n    return res","typescript":"function runningSum(nums: number[]): number[] {\n  const res = new Array<number>(nums.length);\n  let total = 0;\n  for (let i = 0; i < nums.length; i++) {\n    total += nums[i];\n    res[i] = total;\n  }\n  return res;\n}"}$dsa$::jsonb,
  'O(n) build, O(1) query',
  'O(n) or O(1) in-place',
  3,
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  'two-pointers-pattern',
  'Two Pointers Technique',
  'Coordinate converging left/right pointers to eliminate nested pair loops in O(1) extra space.',
  'Two shoppers starting at opposite ends of a sorted price rack can narrow down a target pair sum in one sweep: too high means step left from the right; too low means step right from the left.',
  'Two Pointers replaces O(n²) pair checks with a linear scan whenever the input is sorted, symmetric, or bounded by the smaller endpoint. Each iteration advances at least one pointer inward until left meets right.',
  $dsa$[{"title":"Check why advancing one pointer never skips a valid answer","detail":"In a sorted array, if nums[left] + nums[right] > target, decreasing right is the only move that reduces the sum.","visual":"L -> [ 1, 3, 4, 7, 10 ] <- R   (1 + 10 = 11 > 9 => R--)"},{"title":"Skip consecutive duplicates for unique triplet problems","detail":"After sorting for 3Sum, advance past repeated nums[i] and repeated nums[left] values."}]$dsa$::jsonb,
  $dsa$["Solves sorted pair/triplet sums and rainwater bounds in O(1) extra space.","Sorting first (O(n log n)) often unlocks Two Pointers cleanly."]$dsa$::jsonb,
  $dsa$["Using left <= right when two distinct indices are required.","Forgetting duplicate checks in 3Sum."]$dsa$::jsonb,
  $dsa${"python":"def two_sum_sorted(numbers: list[int], target: int) -> list[int]:\n    left, right = 0, len(numbers) - 1\n    while left < right:\n        s = numbers[left] + numbers[right]\n        if s == target:\n            return [left + 1, right + 1]\n        if s < target:\n            left += 1\n        else:\n            right -= 1\n    return []","typescript":"function twoSumSorted(numbers: number[], target: number): number[] {\n  let left = 0;\n  let right = numbers.length - 1;\n  while (left < right) {\n    const sum = numbers[left] + numbers[right];\n    if (sum === target) return [left + 1, right + 1];\n    if (sum < target) left++;\n    else right--;\n  }\n  return [];\n}"}$dsa$::jsonb,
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  'sliding-window-pattern',
  'Sliding Window Pattern',
  'Track a contiguous range [left..right] incrementally in O(n) total operations.',
  'As a train advances one car forward, you don''t recount every passenger—you subtract the car leaving the back and add the car entering the front.',
  'Sliding Window applies to contiguous subarrays or substrings. Right expands the window one element per step; while a window constraint fails (or holds in minimum-window problems), left shrinks from the back. Every element enters and leaves at most once, guaranteeing O(n) time.',
  $dsa$[{"title":"Expand right and update window state","detail":"Incorporate nums[right] into your running sum, Set, or frequency counter."},{"title":"Shrink left while invariant is violated","detail":"Advance left until the window satisfies the problem condition again, then measure right - left + 1.","visual":"[a b c] a b -> 'a' repeats -> shrink L -> a [b c a] b"}]$dsa$::jsonb,
  $dsa$["Only works on contiguous subarrays/substrings.","Window size is always right - left + 1.","Each pointer moves at most n steps -> O(n) amortized."]$dsa$::jsonb,
  $dsa$["Forgetting to update window counts when advancing left.","Assuming sliding window works when negative numbers make sums non-monotonic."]$dsa$::jsonb,
  $dsa${"python":"def max_profit(prices: list[int]) -> int:\n    min_price = float(\"inf\")\n    best = 0\n    for price in prices:\n        min_price = min(min_price, price)\n        best = max(best, price - min_price)\n    return int(best)","typescript":"function maxProfit(prices: number[]): number {\n  let minPrice = Infinity;\n  let best = 0;\n  for (const price of prices) {\n    minPrice = Math.min(minPrice, price);\n    best = Math.max(best, price - minPrice);\n  }\n  return best;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(1) to O(k)',
  5,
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
  (select id from public.roadmap_stages where slug = 'strings'),
  'strings-patterns',
  'Strings: Frequency Counting, Palindromes & Anagrams',
  'Recognize immutable string costs and solve anagram, palindrome, and character-count problems cleanly.',
  'Two words are anagrams if and only if pouring their Scrabble tiles onto a table leaves the exact same pile counts for ''a'' through ''z''.',
  'Strings in Python, Java, and JavaScript are immutable—repeatedly concatenating str += ch inside a loop allocates O(n²) memory, so collect characters in an array/list and join once. Combining Two Pointers for palindromes with 26-slot frequency arrays or hash maps covers the vast majority of interview string patterns.',
  $dsa$[{"title":"Count frequencies in a fixed array or map","detail":"For lowercase English letters, a 26-integer array indexed by ord(c) - ord('a') runs in O(1) space and compares in O(26) = O(1) time.","visual":"\"anagram\" vs \"nagaram\" -> counts[a:3, g:1, m:1, n:1, r:1] match!"},{"title":"Check palindromes in-place with converging pointers","detail":"Skip punctuation/whitespace if requested, lowercase both ends, and return false on the first mismatch."}]$dsa$::jsonb,
  $dsa$["Strings are immutable: join parts at the end instead of += in loops.","Anagrams share identical character frequency vectors (canonical keys).","Palindromes check s[left] == s[right] inward in O(1) extra space."]$dsa$::jsonb,
  $dsa$["Allocating reversed string copies unnecessarily when O(1)-space Two Pointers works.","Forgetting case-insensitivity or non-alphanumeric skipping in Valid Palindrome."]$dsa$::jsonb,
  $dsa${"python":"def is_anagram(s: str, t: str) -> bool:\n    if len(s) != len(t):\n        return False\n    counts = [0] * 26\n    for cs, ct in zip(s, t):\n        counts[ord(cs) - 97] += 1\n        counts[ord(ct) - 97] -= 1\n    return all(c == 0 for c in counts)","typescript":"function isAnagram(s: string, t: string): boolean {\n  if (s.length !== t.length) return false;\n  const counts = new Array<number>(26).fill(0);\n  for (let i = 0; i < s.length; i++) {\n    counts[s.charCodeAt(i) - 97]++;\n    counts[t.charCodeAt(i) - 97]--;\n  }\n  return counts.every((c) => c === 0);\n}"}$dsa$::jsonb,
  'O(n)',
  'O(1) alphabet / O(n) window',
  6,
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
  (select id from public.roadmap_stages where slug = 'hashing'),
  'hash-maps-and-sets',
  'Hash Maps, Hash Sets & Frequency Maps',
  'Trade O(n) memory for O(1) average lookup, complement matching, and sequence membership tests.',
  'A Hash Map turns ''search the whole room for a partner summing to target'' into ''ask the front desk instantly whether (target - me) already checked in''.',
  'Hash Sets store unique keys for instant existence checks, while Hash Maps map keys to indices, frequencies, or buckets. In problems like Two Sum or Longest Consecutive Sequence, hashing collapses an O(n²) or O(n log n) algorithm down to O(n).',
  $dsa$[{"title":"Store seen items as you iterate once","detail":"Check if complement = target - num exists BEFORE inserting num so an element never pairs with itself.","visual":"nums=[2,7,11], target=9 -> see 2 (map={2:0}) -> see 7 (need 2 -> found idx 0!)"},{"title":"Use Set to find sequence start points","detail":"For Longest Consecutive Sequence, only start counting upward from num if (num - 1) is NOT in the Set."}]$dsa$::jsonb,
  $dsa$["Hash Map / Hash Set lookup, insert, and delete are O(1) on average.","Frequency maps + Bucket Sort solve Top-K Frequent Elements in O(n)."]$dsa$::jsonb,
  $dsa$["Checking map.has(target - num) after inserting num (breaks when target == 2 * num).","Using mutable lists as dictionary keys instead of strings or tuples."]$dsa$::jsonb,
  $dsa${"python":"def two_sum(nums: list[int], target: int) -> list[int]:\n    seen: dict[int, int] = {}\n    for i, num in enumerate(nums):\n        needed = target - num\n        if needed in seen:\n            return [seen[needed], i]\n        seen[num] = i\n    return []","typescript":"function twoSum(nums: number[], target: number): number[] {\n  const seen = new Map<number, number>();\n  for (let i = 0; i < nums.length; i++) {\n    const needed = target - nums[i];\n    if (seen.has(needed)) return [seen.get(needed)!, i];\n    seen.set(nums[i], i);\n  }\n  return [];\n}"}$dsa$::jsonb,
  'O(1) avg lookup, O(n) pass',
  'O(n)',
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
  (select id from public.roadmap_stages where slug = 'sorting'),
  'sorting-algorithms',
  'Sorting: Basic Sorts, Merge Sort & Quicksort',
  'Understand O(n²) elementary sorts, guaranteed O(n log n) Merge Sort, and in-place Quicksort partitioning.',
  'Merge Sort splits a messy deck in half until single cards remain, then zips sorted halves back together; Quicksort picks a pivot card, puts smaller cards left and bigger cards right, and repeats on both sides.',
  'Sorting puts elements in order so duplicates sit adjacent, two pointers work, and binary search applies. Basic sorts (Insertion, Selection, Bubble) take O(n²) time; Merge Sort splits recursively and merges in guaranteed O(n log n) time and O(n) space; Quicksort partitions in O(1) extra space with O(n log n) average runtime (O(n²) worst-case unless randomized).',
  $dsa$[{"title":"Divide & Conquer with Merge Sort","detail":"Recursively sort left half and right half, then merge two sorted halves with two read pointers.","visual":"[5, 2, 3, 1] -> [5,2] [3,1] -> [2,5] [1,3] -> [1, 2, 3, 5]"},{"title":"In-place 3-way Dutch National Flag partitioning","detail":"Maintain low, mid, high pointers to partition 0s, 1s, and 2s in a single O(n) pass and O(1) space."}]$dsa$::jsonb,
  $dsa$["Merge Sort is stable and strictly O(n log n) worst-case.","Randomized Quicksort averages O(n log n) with O(log n) stack space.","Counting / Bucket sort beats O(n log n) when value range is small."]$dsa$::jsonb,
  $dsa$["Picking a fixed first/last element pivot in Quicksort on already-sorted arrays (O(n²) worst case).","Forgetting that JavaScript Array.prototype.sort() sorts lexicographically as strings unless given (a, b) => a - b."]$dsa$::jsonb,
  $dsa${"python":"def merge_sort(nums: list[int]) -> list[int]:\n    if len(nums) <= 1:\n        return nums\n    mid = len(nums) // 2\n    left = merge_sort(nums[:mid])\n    right = merge_sort(nums[mid:])\n    merged: list[int] = []\n    i = j = 0\n    while i < len(left) and j < len(right):\n        if left[i] <= right[j]:\n            merged.append(left[i]); i += 1\n        else:\n            merged.append(right[j]); j += 1\n    merged.extend(left[i:])\n    merged.extend(right[j:])\n    return merged","typescript":"function sortColors(nums: number[]): void {\n  let low = 0, mid = 0, high = nums.length - 1;\n  while (mid <= high) {\n    if (nums[mid] === 0) {\n      [nums[low], nums[mid]] = [nums[mid], nums[low]];\n      low++; mid++;\n    } else if (nums[mid] === 1) {\n      mid++;\n    } else {\n      [nums[mid], nums[high]] = [nums[high], nums[mid]];\n      high--;\n    }\n  }\n}"}$dsa$::jsonb,
  'O(n log n)',
  'O(n) Merge / O(log n) Quick',
  8,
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  'binary-search-pattern',
  'Binary Search, Boundaries & Search on Answers',
  'Halve sorted arrays, find exact first/last boundaries, and search monotonic feasibility ranges in O(log n).',
  'Just like guessing a number between 1 and 1,000,000 in 20 guesses, every comparison throws away half of all remaining possibilities.',
  'Binary Search handles three key tasks: (1) finding an exact target in [left, right], (2) finding the leftmost/rightmost insertion boundary when duplicates exist by saving candidate = mid and continuing inward, and (3) Binary Search on Answers, where you search a monotonic range [minCap, maxCap] using a feasibility check.',
  $dsa$[{"title":"Keep inclusive bounds [left, right] for standard search","detail":"Use mid = left + Math.floor((right - left) / 2) and move left = mid + 1 or right = mid - 1 strictly."},{"title":"Track best candidate for boundaries and answers","detail":"When finding the first position (lower bound) or minimum valid speed, record ans = mid when valid, then shrink right = mid - 1 to check smaller values.","visual":"nums=[5,7,7,8,8,10], target=8 -> leftBound: keep shrinking right when nums[mid]==8 -> idx 3"}]$dsa$::jsonb,
  $dsa$["O(log n) cuts 10^6 items down to ~20 comparisons.","Binary search on answers turns optimization problems into yes/no feasibility functions.","In rotated sorted arrays, one side around mid is always strictly sorted."]$dsa$::jsonb,
  $dsa$["Infinite loop when updating left = mid or right = mid under while (left <= right).","Forgetting <= when checking whether left half is sorted in rotated arrays (left == mid)."]$dsa$::jsonb,
  $dsa${"python":"def lower_bound(nums: list[int], target: int) -> int:\n    left, right = 0, len(nums) - 1\n    ans = -1\n    while left <= right:\n        mid = left + (right - left) // 2\n        if nums[mid] >= target:\n            if nums[mid] == target:\n                ans = mid\n            right = mid - 1\n        else:\n            left = mid + 1\n    return ans","typescript":"function binarySearch(nums: number[], target: number): number {\n  let left = 0, right = nums.length - 1;\n  while (left <= right) {\n    const mid = left + Math.floor((right - left) / 2);\n    if (nums[mid] === target) return mid;\n    if (nums[mid] < target) left = mid + 1;\n    else right = mid - 1;\n  }\n  return -1;\n}"}$dsa$::jsonb,
  'O(log n) / O(n log R)',
  'O(1)',
  9,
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
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  'linked-lists-fast-slow',
  'Singly Linked Lists, Reversal & Fast/Slow Pointers',
  'Rewire next pointers safely with sentinel dummy nodes, reversal loops, and Floyd''s Tortoise & Hare.',
  'A linked list is a chain of paper clues—always write down the next address before erasing where the current card points.',
  'Linked lists trade random O(1) indexing for O(1) pointer splicing without shifting elements. Sentinel dummy nodes eliminate special head logic when merging or removing nodes, and Fast (2x) + Slow (1x) pointers detect cycles and locate midpoints in O(1) space.',
  $dsa$[{"title":"Save next before flipping curr.next","detail":"nxt = curr.next; curr.next = prev; prev = curr; curr = nxt.","visual":"null <- [1] <- [2]   [3] -> null"},{"title":"Use Fast (2 steps) & Slow (1 step) pointers","detail":"Always guard while (fast && fast.next) before stepping. When fast reaches null, slow sits at the midpoint; if a cycle exists, fast laps slow."}]$dsa$::jsonb,
  $dsa$["Dummy nodes simplify building and merging sorted lists.","Floyd's algorithm finds cycles in O(1) space."]$dsa$::jsonb,
  $dsa$["Overwriting curr.next before saving it.","Leaving a cycle when splitting and reordering a list."]$dsa$::jsonb,
  $dsa${"python":"def reverse_list(head):\n    prev, curr = None, head\n    while curr:\n        nxt = curr.next\n        curr.next = prev\n        prev, curr = curr, nxt\n    return prev","typescript":"function reverseList(head: ListNode | null): ListNode | null {\n  let prev: ListNode | null = null;\n  let curr = head;\n  while (curr !== null) {\n    const nxt = curr.next;\n    curr.next = prev;\n    prev = curr;\n    curr = nxt;\n  }\n  return prev;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(1)',
  10,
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
  (select id from public.roadmap_stages where slug = 'stacks'),
  'stacks-and-monotonic-stack',
  'Stacks, Parentheses & Monotonic Stacks',
  'Match nested expressions in LIFO order and answer next-greater/warmer queries in O(n).',
  'Think of a cafeteria plate dispenser: the latest plate pushed on top is always popped first. A monotonic stack keeps plates sorted—when a larger one arrives, smaller plates underneath pop and resolve immediately.',
  'Stacks excel at balanced parentheses, undo history, and maintaining a monotonic increasing/decreasing sequence of unresolved indices. Because each index is pushed once and popped at most once, Monotonic Stack problems run in O(n) total time.',
  $dsa$[{"title":"Match brackets with a closing-to-opening map","detail":"Push openers; on a closer, verify stack isn't empty and top matches the expected opener."},{"title":"Pop resolved smaller elements in Monotonic Stack","detail":"Store indices on the stack; when current > stack top's value, pop index prev and record distance i - prev.","visual":"[73, 74, 75, 71, 69, 72] -> 72 pops 69 (+1) and 71 (+2)"}]$dsa$::jsonb,
  $dsa$["Push/pop are O(1); monotonic stack runs in O(n) amortized.","Store indices (not just values) when widths or distances matter."]$dsa$::jsonb,
  $dsa$["Peeking or popping an empty stack.","Forgetting to verify the stack is completely empty after scanning brackets."]$dsa$::jsonb,
  $dsa${"python":"def daily_temperatures(temps: list[int]) -> list[int]:\n    ans = [0] * len(temps)\n    stack: list[int] = []\n    for i, t in enumerate(temps):\n        while stack and t > temps[stack[-1]]:\n            prev = stack.pop()\n            ans[prev] = i - prev\n        stack.append(i)\n    return ans","typescript":"function dailyTemperatures(temps: number[]): number[] {\n  const ans = new Array<number>(temps.length).fill(0);\n  const stack: number[] = [];\n  for (let i = 0; i < temps.length; i++) {\n    while (stack.length > 0 && temps[i] > temps[stack[stack.length - 1]]) {\n      const prev = stack.pop()!;\n      ans[prev] = i - prev;\n    }\n    stack.push(i);\n  }\n  return ans;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(n)',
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
  (select id from public.roadmap_stages where slug = 'queues'),
  'queues-and-monotonic-deque',
  'Queues, Deques & Monotonic Queues',
  'Manage FIFO streams and maintain sliding-window maximums/minimums in O(1) amortized time using a deque.',
  'A standard queue serves people first-come-first-served. A Monotonic Deque works like a sliding VIP window: anyone newer AND stronger makes older weaker candidates behind them irrelevant, so we kick them out from the back immediately.',
  'Queues enforce First-In, First-Out (FIFO) ordering (crucial for BFS and rate limiters). Double-ended queues (deques, collections.deque in Python) support O(1) push and pop at both ends. A Monotonic Decreasing Deque stores candidate indices in descending value order so index 0 is always the maximum of the active sliding window.',
  $dsa$[{"title":"Evict expired indices from the front","detail":"Whenever deque[0] <= i - k (outside the k-sized window), popLeft() to discard it."},{"title":"Evict dominated values from the back","detail":"While nums[deque[-1]] <= nums[i], pop from the back because the older smaller value can never be the window maximum again.","visual":"Window k=3 on [1,3,-1,-3,5]: deque stores indices of decreasing values -> front is max!"}]$dsa$::jsonb,
  $dsa$["Use deque or a head-index pointer in JS instead of array.shift() (which is O(n)).","Monotonic Queue solves Sliding Window Maximum in O(n) total time."]$dsa$::jsonb,
  $dsa$["Using JavaScript Array.shift() inside large BFS/window loops causing hidden O(n²) slowdowns.","Storing values instead of indices in a Monotonic Deque (making window expiry checks impossible)."]$dsa$::jsonb,
  $dsa${"python":"from collections import deque\n\ndef max_sliding_window(nums: list[int], k: int) -> list[int]:\n    dq: deque[int] = deque()\n    res: list[int] = []\n    for i, num in enumerate(nums):\n        if dq and dq[0] <= i - k:\n            dq.popleft()\n        while dq and nums[dq[-1]] <= num:\n            dq.pop()\n        dq.append(i)\n        if i >= k - 1:\n            res.append(nums[dq[0]])\n    return res","typescript":"function maxSlidingWindow(nums: number[], k: number): number[] {\n  const dq: number[] = [];\n  let head = 0;\n  const res: number[] = [];\n  for (let i = 0; i < nums.length; i++) {\n    if (head < dq.length && dq[head] <= i - k) head++;\n    while (dq.length > head && nums[dq[dq.length - 1]] <= nums[i]) {\n      dq.pop();\n    }\n    dq.push(i);\n    if (i >= k - 1) res.push(nums[dq[head]]);\n  }\n  return res;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(k) to O(n)',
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
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  'backtracking-decision-trees',
  'Recursion & Backtracking: Subsets, Permutations & Combinations',
  'Explore decision trees systematically with the Choose → Explore → Unchoose pattern.',
  'Walk a maze with chalk: mark your path forward (Choose), check the branch (Explore), and erase the last step back to the junction (Unchoose) before trying the next door.',
  'Backtracking enumerates subsets, combinations, and permutations via DFS over a choice tree. Passing a start index avoids duplicate combinations, while a used[] boolean array orders permutations. Always clone mutable path arrays when recording valid leaf snapshots.',
  $dsa$[{"title":"Choose the decision tree shape","detail":"Subsets/Combinations iterate i from start..n-1; Permutations iterate 0..n-1 skipping used[i].","visual":"[] -> [1] -> [1,2] -> pop -> [1] -> [1,3] -> pop -> [] -> [2]"},{"title":"Clone path on capture & undo state on return","detail":"Append [...path] / path.copy() so subsequent pops don't wipe previously saved answers."}]$dsa$::jsonb,
  $dsa$["Template: if goal -> save copy; loop choices -> choose, recurse, unchoose.","Sort first when skipping consecutive duplicates."]$dsa$::jsonb,
  $dsa$["Pushing path reference directly into results.","Forgetting to reset path.pop() or used[i] = false after returning."]$dsa$::jsonb,
  $dsa${"python":"def subsets(nums: list[int]) -> list[list[int]]:\n    res: list[list[int]] = []\n    path: list[int] = []\n    def dfs(start: int) -> None:\n        res.append(path.copy())\n        for i in range(start, len(nums)):\n            path.append(nums[i])\n            dfs(i + 1)\n            path.pop()\n    dfs(0)\n    return res","typescript":"function subsets(nums: number[]): number[][] {\n  const res: number[][] = [];\n  const path: number[] = [];\n  function dfs(start: number) {\n    res.push([...path]);\n    for (let i = start; i < nums.length; i++) {\n      path.push(nums[i]);\n      dfs(i + 1);\n      path.pop();\n    }\n  }\n  dfs(0);\n  return res;\n}"}$dsa$::jsonb,
  'O(n · 2ⁿ) / O(n · n!)',
  'O(n) stack',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  'binary-trees-dfs-bfs',
  'Binary Trees: Traversals, Depth & Diameter',
  'Master Pre/In/Post-order DFS, level-order Queue BFS, subtree depth, and diameter calculation.',
  'DFS dives down one branch all the way to a leaf before returning; BFS sweeps horizontally across each generation level by level. Tree diameter asks at each node: what is the longest path passing through me (leftHeight + rightHeight)?',
  'Binary trees are acyclic hierarchies where every node has left and right children. Post-order DFS computes child heights first so parent nodes can derive both max depth (1 + max(L, R)) and global diameter (max across all nodes of L + R) in a single O(n) pass. Level-order BFS captures levelSize before each wave.',
  $dsa$[{"title":"Compute depth & diameter together bottom-up","detail":"At each node return 1 + max(leftH, rightH) up to parent, while updating bestDiameter = max(bestDiameter, leftH + rightH).","visual":"Node height = 1 + max(L, R) | Longest path through node = L + R"},{"title":"Snapshot queue length for Level-Order BFS","detail":"Capture levelSize = q.length before popping nodes so each level forms a clean array."}]$dsa$::jsonb,
  $dsa$["DFS uses O(h) recursion stack; BFS uses O(w) queue memory.","Returning height while updating a diameter variable solves Diameter of Binary Tree in O(n) (not O(n²))."]$dsa$::jsonb,
  $dsa$["Recomputing height from scratch at every node for Diameter, turning O(n) into O(n²).","Confusing edge-count diameter with node-count depth."]$dsa$::jsonb,
  $dsa${"python":"def diameter_of_binary_tree(root) -> int:\n    best = 0\n    def depth(node) -> int:\n        nonlocal best\n        if not node:\n            return 0\n        left = depth(node.left)\n        right = depth(node.right)\n        best = max(best, left + right)\n        return 1 + max(left, right)\n    depth(root)\n    return best","typescript":"function diameterOfBinaryTree(root: TreeNode | null): number {\n  let best = 0;\n  function depth(node: TreeNode | null): number {\n    if (!node) return 0;\n    const left = depth(node.left);\n    const right = depth(node.right);\n    best = Math.max(best, left + right);\n    return 1 + Math.max(left, right);\n  }\n  depth(root);\n  return best;\n}"}$dsa$::jsonb,
  'O(n)',
  'O(h) DFS / O(n) BFS',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  'binary-search-trees',
  'Binary Search Trees (BST)',
  'Enforce ancestor (min, max) bounds, find split-point LCAs in O(h), and read sorted values via In-Order traversal.',
  'A BST is Binary Search frozen into node pointers: every node acts as a pivot separating strictly smaller values on its left from strictly larger values on its right.',
  'In a valid BST, all left-subtree descendants must be strictly less than the root—not just the immediate child. Validating top-down with inherited (low, high) bounds handles deep violations, and In-Order traversal (Left → Node → Right) visits elements in sorted ascending order.',
  $dsa$[{"title":"Pass tight ancestor intervals downward","detail":"Left child inherits (low, node.val); right child inherits (node.val, high)."},{"title":"In-Order visits BST in sorted order","detail":"Stop early on the kth visited node to find Kth Smallest in O(h + k)."}]$dsa$::jsonb,
  $dsa$["Search, insert, and LCA take O(h) time.","In-Order traversal yields ascending sorted values."]$dsa$::jsonb,
  $dsa$["Checking only root.left.val < root.val < root.right.val during BST validation."]$dsa$::jsonb,
  $dsa${"python":"def is_valid_bst(root, low=float(\"-inf\"), high=float(\"inf\")) -> bool:\n    if not root:\n        return True\n    if not (low < root.val < high):\n        return False\n    return is_valid_bst(root.left, low, root.val) and is_valid_bst(root.right, root.val, high)","typescript":"function isValidBST(root: TreeNode | null, low = -Infinity, high = Infinity): boolean {\n  if (!root) return true;\n  if (root.val <= low || root.val >= high) return false;\n  return isValidBST(root.left, low, root.val) && isValidBST(root.right, root.val, high);\n}"}$dsa$::jsonb,
  'O(h) search, O(n) validate',
  'O(h)',
  15,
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
  (select id from public.roadmap_stages where slug = 'heaps'),
  'heaps-and-priority-queues',
  'Heaps, Priority Queues & Top-K Problems',
  'Access extrema in O(1) and maintain Top-K elements or K-way merges in O(log k) per step.',
  'To keep track of the 3 fastest runners in a marathon without saving everyone, keep a tiny podium of size 3 and kick out the slowest person on the podium whenever someone faster finishes.',
  'A Binary Heap is an array-backed complete binary tree satisfying parent <= child (Min Heap) or parent >= child (Max Heap). To find the Kth Largest items in O(n log k) time and O(k) memory, keep a Min Heap of size K so anything smaller falls off immediately.',
  $dsa$[{"title":"Maintain a size-K Min Heap for Top-K Largest","detail":"Push each item, and if heap.length > k, pop the smallest.","visual":"Stream [4, 5, 8, 2], k=3 -> MinHeap=[4, 5, 8] -> top = 4"},{"title":"K-way merge with a Min Heap","detail":"Store the active head of each of K sorted lists in the heap to always emit the global minimum."}]$dsa$::jsonb,
  $dsa$["Peek O(1), push/pop O(log k), build heap O(n).","In Python use heapq (negate values for Max Heap)."]$dsa$::jsonb,
  $dsa$["Sorting the entire O(n log n) input when a size-k heap gives O(n log k)."]$dsa$::jsonb,
  $dsa${"python":"import heapq\n\ndef find_kth_largest(nums: list[int], k: int) -> int:\n    heap: list[int] = []\n    for num in nums:\n        heapq.heappush(heap, num)\n        if len(heap) > k:\n            heapq.heappop(heap)\n    return heap[0]","typescript":"// Compact MinHeap helper for TypeScript\nclass MinHeap {\n  private a: number[] = [];\n  get size() { return this.a.length; }\n  peek() { return this.a[0]; }\n  push(v: number) {\n    this.a.push(v);\n    for (let i = this.a.length - 1; i > 0; ) {\n      const p = (i - 1) >> 1;\n      if (this.a[p] <= this.a[i]) break;\n      [this.a[p], this.a[i]] = [this.a[i], this.a[p]];\n      i = p;\n    }\n  }\n  pop(): number | undefined {\n    const top = this.a[0], last = this.a.pop();\n    if (this.a.length && last !== undefined) {\n      this.a[0] = last;\n      for (let i = 0; ; ) {\n        let s = i, l = 2 * i + 1, r = 2 * i + 2;\n        if (l < this.a.length && this.a[l] < this.a[s]) s = l;\n        if (r < this.a.length && this.a[r] < this.a[s]) s = r;\n        if (s === i) break;\n        [this.a[i], this.a[s]] = [this.a[s], this.a[i]];\n        i = s;\n      }\n    }\n    return top;\n  }\n}"}$dsa$::jsonb,
  'O(n log k)',
  'O(k)',
  16,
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
  'Graphs: BFS, DFS & Grid Components',
  'Traverse adjacency lists and 2D grids safely with visited sets and multi-source BFS waves.',
  'Unlike trees, graphs can loop in circles—so drop a visited breadcrumb on every node as soon as you discover it.',
  'Graphs consist of vertices (V) and edges (E), represented via adjacency lists or 4-directional 2D grids. Use DFS to explore connected components or clone pointer graphs, and BFS (single or multi-source) to compute minimum steps across unweighted edges.',
  $dsa$[{"title":"Mark visited on enqueue in BFS","detail":"Adding a neighbor to visited right when enqueueing prevents duplicate queue insertions."},{"title":"Initialize Multi-Source BFS with all starting points","detail":"Push every initially rotten orange or starting source at wave 0 before popping."}]$dsa$::jsonb,
  $dsa$["Graph BFS and DFS run in O(V + E) time.","Always guard against cycles with a visited set or map."]$dsa$::jsonb,
  $dsa$["Marking visited when popping instead of pushing in BFS, causing TLE on dense grids."]$dsa$::jsonb,
  $dsa${"python":"def num_islands(grid: list[list[str]]) -> int:\n    rows, cols = len(grid), len(grid[0])\n    count = 0\n    def dfs(r: int, c: int) -> None:\n        if r < 0 or c < 0 or r >= rows or c >= cols or grid[r][c] != \"1\":\n            return\n        grid[r][c] = \"0\"\n        for dr, dc in ((1,0), (-1,0), (0,1), (0,-1)):\n            dfs(r + dr, c + dc)\n    for r in range(rows):\n        for c in range(cols):\n            if grid[r][c] == \"1\":\n                count += 1\n                dfs(r, c)\n    return count","typescript":"function numIslands(grid: string[][]): number {\n  const rows = grid.length, cols = grid[0].length;\n  let count = 0;\n  function dfs(r: number, c: number) {\n    if (r < 0 || c < 0 || r >= rows || c >= cols || grid[r][c] !== \"1\") return;\n    grid[r][c] = \"0\";\n    dfs(r + 1, c); dfs(r - 1, c); dfs(r, c + 1); dfs(r, c - 1);\n  }\n  for (let r = 0; r < rows; r++) {\n    for (let c = 0; c < cols; c++) {\n      if (grid[r][c] === \"1\") { count++; dfs(r, c); }\n    }\n  }\n  return count;\n}"}$dsa$::jsonb,
  'O(V + E)',
  'O(V)',
  17,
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
  'Cycle Detection, Topological Sort & Shortest Paths',
  'Order dependency DAGs with Kahn''s algorithm, detect cycles, and compute weighted shortest paths via Dijkstra.',
  'To finish classes with prerequisites, always take classes whose remaining prerequisite count is 0, then unlock courses depending on them. If classes remain locked, there is a circular dependency.',
  'Directed graphs model dependencies and weighted networks. Kahn''s Topological Sort processes nodes with indegree == 0 via BFS—if fewer than V nodes finish, a cycle exists. For weighted graphs with non-negative edges, Dijkstra''s algorithm uses a Min Heap to settle closest nodes in O(E log V).',
  $dsa$[{"title":"Kahn's Topological Sort for DAGs & Cycle Detection","detail":"Track indegree[v] for all edges u -> v. Enqueue indegree 0 nodes and decrement neighbors as you pop.","visual":"indegree=[0,1,1] -> pop 0 -> unlock 1 -> pop 1 -> unlock 2 -> cycle-free!"},{"title":"Dijkstra's Min-Heap Relaxation","detail":"Pop (dist, u); ignore stale entries if dist > best[u], else relax edges u -> v."}]$dsa$::jsonb,
  $dsa$["Topological sort exists if and only if a directed graph is a DAG (no cycles).","Dijkstra requires non-negative edge weights."]$dsa$::jsonb,
  $dsa$["Reversing prerequisite edge direction when building adjacency lists.","Applying Dijkstra when edge weights can be negative (use Bellman-Ford)."]$dsa$::jsonb,
  $dsa${"python":"from collections import deque\n\ndef can_finish(n: int, prerequisites: list[list[int]]) -> bool:\n    adj = [[] for _ in range(n)]\n    indegree = [0] * n\n    for course, pre in prerequisites:\n        adj[pre].append(course)\n        indegree[course] += 1\n    q = deque([i for i in range(n) if indegree[i] == 0])\n    taken = 0\n    while q:\n        curr = q.popleft()\n        taken += 1\n        for nxt in adj[curr]:\n            indegree[nxt] -= 1\n            if indegree[nxt] == 0:\n                q.append(nxt)\n    return taken == n","typescript":"function canFinish(numCourses: number, prerequisites: number[][]): boolean {\n  const adj: number[][] = Array.from({ length: numCourses }, () => []);\n  const indegree = new Array<number>(numCourses).fill(0);\n  for (const [course, pre] of prerequisites) {\n    adj[pre].push(course);\n    indegree[course]++;\n  }\n  const q: number[] = [];\n  for (let i = 0; i < numCourses; i++) if (indegree[i] === 0) q.push(i);\n  let head = 0;\n  while (head < q.length) {\n    const curr = q[head++];\n    for (const nxt of adj[curr]) {\n      if (--indegree[nxt] === 0) q.push(nxt);\n    }\n  }\n  return q.length === numCourses;\n}"}$dsa$::jsonb,
  'O(V + E) / O(E log V)',
  'O(V + E)',
  18,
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
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  'disjoint-set-union',
  'Disjoint Set Union (Union-Find)',
  'Merge groups dynamically and detect undirected graph cycles in near-constant amortized O(α(n)) time.',
  'Think of corporate mergers: each group elects one CEO (representative). Path compression connects every employee directly to the top CEO when you ask who leads them, making future lookups instantaneous.',
  'Disjoint Set Union (DSU) maintains partitioned sets under two operations: find(x) returns the root representative of x''s set, and union(a, b) merges two sets. Combining Path Compression in find() with Union by Rank/Size reduces tree depth to virtually flat (inverse Ackermann α(n) <= 4).',
  $dsa$[{"title":"Implement find(x) with path compression","detail":"If parent[x] != x, set parent[x] = find(parent[x]) recursively so all nodes along the path point straight to the root.","visual":"1 -> 2 -> 3 (root)  ==find(1)==>  1 -> 3 and 2 -> 3"},{"title":"Implement union(a, b) by rank or size","detail":"Attach the smaller/shorter tree under the larger tree's root. If find(a) == find(b) already, adding edge (a, b) creates a cycle!"}]$dsa$::jsonb,
  $dsa$["union(a, b) returning false immediately detects an undirected cycle.","Path compression + union by rank achieves amortized O(α(n)) ≈ O(1) per operation.","Core building block for Kruskal's Minimum Spanning Tree."]$dsa$::jsonb,
  $dsa$["Forgetting to merge roots (rootA = find(a), rootB = find(b)) instead of setting parent[a] = b directly.","Applying DSU to directed cycle detection where Kahn's or 3-color DFS is required."]$dsa$::jsonb,
  $dsa${"python":"class UnionFind:\n    def __init__(self, n: int) -> None:\n        self.parent = list(range(n))\n        self.rank = [0] * n\n\n    def find(self, x: int) -> int:\n        if self.parent[x] != x:\n            self.parent[x] = self.find(self.parent[x])\n        return self.parent[x]\n\n    def union(self, a: int, b: int) -> bool:\n        ra, rb = self.find(a), self.find(b)\n        if ra == rb:\n            return False  # Already connected -> cycle!\n        if self.rank[ra] < self.rank[rb]:\n            ra, rb = rb, ra\n        self.parent[rb] = ra\n        if self.rank[ra] == self.rank[rb]:\n            self.rank[ra] += 1\n        return True","typescript":"class UnionFind {\n  parent: number[];\n  rank: number[];\n  constructor(n: number) {\n    this.parent = Array.from({ length: n }, (_, i) => i);\n    this.rank = new Array(n).fill(0);\n  }\n  find(x: number): number {\n    if (this.parent[x] !== x) {\n      this.parent[x] = this.find(this.parent[x]);\n    }\n    return this.parent[x];\n  }\n  union(a: number, b: number): boolean {\n    let ra = this.find(a), rb = this.find(b);\n    if (ra === rb) return false;\n    if (this.rank[ra] < this.rank[rb]) [ra, rb] = [rb, ra];\n    this.parent[rb] = ra;\n    if (this.rank[ra] === this.rank[rb]) this.rank[ra]++;\n    return true;\n  }\n}"}$dsa$::jsonb,
  'O(α(n)) ≈ O(1) per op',
  'O(n)',
  19,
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
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  'greedy-algorithms',
  'Greedy Choices & Interval Scheduling',
  'Prove when sorting intervals or discarding negative prefixes yields a global optimum without DP.',
  'If you want to attend the maximum number of non-overlapping meetings today, pick the meeting that ends earliest—leaving the maximum remaining time for future meetings.',
  'Greedy algorithms make a locally optimal step and never backtrack. Sorting intervals by start time handles merging overlaps, while sorting by end time maximizes non-overlapping schedules. Kadane''s algorithm drops negative prefix sums greedily in O(n) time.',
  $dsa$[{"title":"Interval Merge vs Non-Overlapping Selection","detail":"Sort by start time to merge overlapping intervals; sort by END time when removing the fewest intervals to avoid overlaps.","visual":"Keep earliest-ending [1,2] over [1,4] so [2,3] still fits!"},{"title":"Verify with a quick counterexample test","detail":"Test small tricky inputs (like coins [1,3,4] for 6) to make sure greedy doesn't miss a better global combination."}]$dsa$::jsonb,
  $dsa$["Sort by start time for merging; sort by end time for scheduling.","Kadane's resets currentSum to nums[i] whenever currentSum < 0."]$dsa$::jsonb,
  $dsa$["Sorting by start time instead of end time for interval removal/scheduling."]$dsa$::jsonb,
  $dsa${"python":"def erase_overlap_intervals(intervals: list[list[int]]) -> int:\n    intervals.sort(key=lambda x: x[1])\n    removed = 0\n    prev_end = intervals[0][1]\n    for start, end in intervals[1:]:\n        if start < prev_end:\n            removed += 1\n        else:\n            prev_end = end\n    return removed","typescript":"function maxSubArray(nums: number[]): number {\n  let curr = nums[0];\n  let best = nums[0];\n  for (let i = 1; i < nums.length; i++) {\n    curr = Math.max(nums[i], curr + nums[i]);\n    best = Math.max(best, curr);\n  }\n  return best;\n}"}$dsa$::jsonb,
  'O(n) or O(n log n)',
  'O(1) to O(n)',
  20,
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
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'dynamic-programming-1d-2d',
  'Dynamic Programming: Memoization, Tabulation, 1D & 2D',
  'Cache overlapping recursive subproblems top-down (memoization) or compute tables bottom-up (tabulation).',
  'If you already computed the best way to climb 4 stairs and save it in a notebook, computing step 5 only checks step 4 and step 3 instead of re-exploring everything from ground zero.',
  'Dynamic Programming solves optimization and counting problems with Optimal Substructure and Overlapping Subproblems. Start by defining dp[state] clearly in English, write the recurrence transition and base cases, then implement either top-down recursion + memoization or bottom-up iterative tabulation.',
  $dsa$[{"title":"Top-Down Memoization -> Bottom-Up Tabulation","detail":"Write the natural recursive relation first with a cache map/array, then reverse the iteration order into a loop for O(1) space optimization.","visual":"dp[i] = max(dp[i-1], nums[i] + dp[i-2])"},{"title":"Scale from 1D state to 2D tables","detail":"Use 2D dp[i][j] when state depends on two indices (two strings, or item index + remaining capacity)."}]$dsa$::jsonb,
  $dsa$["Always state what dp[i] represents before coding loops.","1D transitions looking back k steps often compress to O(1) variables."]$dsa$::jsonb,
  $dsa$["Allocating length n instead of n + 1 when index 0 represents empty state.","Iterating in the wrong order before dependencies are computed."]$dsa$::jsonb,
  $dsa${"python":"def rob(nums: list[int]) -> int:\n    rob1 = rob2 = 0\n    for n in nums:\n        rob1, rob2 = rob2, max(n + rob1, rob2)\n    return rob2","typescript":"function rob(nums: number[]): number {\n  let rob1 = 0, rob2 = 0;\n  for (const n of nums) {\n    const next = Math.max(n + rob1, rob2);\n    rob1 = rob2;\n    rob2 = next;\n  }\n  return rob2;\n}"}$dsa$::jsonb,
  'O(states · transitions)',
  'O(states) or O(1)',
  21,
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
  'knapsack-and-subsequences',
  'Knapsack & Subsequence DP Patterns',
  'Master 0/1 Knapsack, Unbounded Coin Change, and 2D Longest Common Subsequence state transitions.',
  'In 0/1 Knapsack, each item can be taken at most once, so iterate capacity backward to avoid reusing the same item twice; in Unbounded Knapsack (Coin Change), iterate forward because coins are unlimited.',
  'Two families dominate intermediate DP interviews: Knapsack (choosing subsets to hit a target capacity/sum, either 0/1 once-per-item or unbounded) and Subsequences (aligning prefixes of two strings via dp[i][j]). Recognizing loop direction in 1D space-optimized Knapsack prevents subtle double-counting bugs.',
  $dsa$[{"title":"0/1 Knapsack backward capacity loop","detail":"For Partition Equal Subset Sum, update dp[s] = dp[s] || dp[s - num] from target down to num so each number contributes at most once.","visual":"nums=[1,5,11,5], half=11 -> iterate s from 11 down to num"},{"title":"2D Subsequence Matching","detail":"In LCS, if s1[i-1] == s2[j-1], take 1 + dp[i-1][j-1]; otherwise max(dp[i-1][j], dp[i][j-1])."}]$dsa$::jsonb,
  $dsa$["0/1 Knapsack loops capacity backward; Unbounded Knapsack loops capacity forward.","2D string DP aligns prefixes of length i and j."]$dsa$::jsonb,
  $dsa$["Looping forward in 1D 0/1 Knapsack and accidentally reusing the same element multiple times."]$dsa$::jsonb,
  $dsa${"python":"def can_partition(nums: list[int]) -> bool:\n    total = sum(nums)\n    if total % 2 != 0:\n        return False\n    target = total // 2\n    dp = [False] * (target + 1)\n    dp[0] = True\n    for num in nums:\n        for s in range(target, num - 1, -1):\n            dp[s] = dp[s] or dp[s - num]\n    return dp[target]","typescript":"function longestCommonSubsequence(text1: string, text2: string): number {\n  const m = text1.length, n = text2.length;\n  const dp = Array.from({ length: m + 1 }, () => new Array<number>(n + 1).fill(0));\n  for (let i = 1; i <= m; i++) {\n    for (let j = 1; j <= n; j++) {\n      dp[i][j] =\n        text1[i - 1] === text2[j - 1]\n          ? 1 + dp[i - 1][j - 1]\n          : Math.max(dp[i - 1][j], dp[i][j - 1]);\n    }\n  }\n  return dp[m][n];\n}"}$dsa$::jsonb,
  'O(n · target) / O(m · n)',
  'O(target) / O(m · n)',
  22,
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
  (select id from public.roadmap_stages where slug = 'tries'),
  'tries-prefix-trees',
  'Tries (Prefix Trees)',
  'Index string dictionaries character-by-character for O(L) prefix queries, autocomplete, and wildcard DFS.',
  'Instead of storing ''cat'', ''car'', and ''cart'' separately, share the common ''c -> a'' hallway and hang an ''end-of-word'' flag on each node that completes a real word.',
  'A Trie (Prefix Tree) stores strings along tree edges keyed by character. Every TrieNode holds a children map (or 26-slot array) and an isEnd boolean. Searching a word or checking startsWith(prefix) takes O(L) time independent of how many thousands of words live in the dictionary.',
  $dsa$[{"title":"Walk or create child nodes on insert","detail":"Start at root; for each character c, create a child node if missing, step into it, and set node.isEnd = true on completion.","visual":"root -> 'a' -> 'p' -> 'p' (isEnd=true) -> 'l' -> 'e' (isEnd=true)"},{"title":"Combine Trie with DFS for '.' wildcards","detail":"When encountering '.', branch recursively across all existing children of the current TrieNode."}]$dsa$::jsonb,
  $dsa$["Insert, exact search, and prefix search all take O(L) where L is word length.","isEnd distinguishes a full inserted word ('app') from a prefix of a longer word ('apple')."]$dsa$::jsonb,
  $dsa$["Returning true for search('app') when only 'apple' was inserted because isEnd wasn't checked."]$dsa$::jsonb,
  $dsa${"python":"class TrieNode:\n    def __init__(self) -> None:\n        self.children: dict[str, TrieNode] = {}\n        self.is_end = False\n\nclass Trie:\n    def __init__(self) -> None:\n        self.root = TrieNode()\n\n    def insert(self, word: str) -> None:\n        node = self.root\n        for ch in word:\n            node = node.children.setdefault(ch, TrieNode())\n        node.is_end = True\n\n    def search(self, word: str) -> bool:\n        node = self._find(word)\n        return bool(node and node.is_end)\n\n    def startsWith(self, prefix: str) -> bool:\n        return self._find(prefix) is not None\n\n    def _find(self, s: str) -> TrieNode | None:\n        node = self.root\n        for ch in s:\n            if ch not in node.children:\n                return None\n            node = node.children[ch]\n        return node","typescript":"class TrieNode {\n  children = new Map<string, TrieNode>();\n  isEnd = false;\n}\nclass Trie {\n  private root = new TrieNode();\n  insert(word: string): void {\n    let node = this.root;\n    for (const ch of word) {\n      if (!node.children.has(ch)) node.children.set(ch, new TrieNode());\n      node = node.children.get(ch)!;\n    }\n    node.isEnd = true;\n  }\n  search(word: string): boolean {\n    const node = this.walk(word);\n    return Boolean(node?.isEnd);\n  }\n  startsWith(prefix: string): boolean {\n    return this.walk(prefix) !== null;\n  }\n  private walk(s: string): TrieNode | null {\n    let node: TrieNode | undefined = this.root;\n    for (const ch of s) {\n      node = node.children.get(ch);\n      if (!node) return null;\n    }\n    return node;\n  }\n}"}$dsa$::jsonb,
  'O(L) per operation',
  'O(total characters)',
  23,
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
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  'bit-manipulation',
  'Bit Manipulation & XOR Patterns',
  'Apply AND, OR, XOR, shifts, and Brian Kernighan''s n & (n - 1) trick for O(1)-space solutions.',
  'XOR (^) is like a light switch with memory: flipping the same switch twice cancels out completely (x ^ x = 0), leaving only any single unpaired element.',
  'Bitwise operators inspect and transform individual binary bits in single CPU instructions. Key identities include x ^ x = 0 and x ^ 0 = x (for finding unique items), (n & 1) to test parity, and n & (n - 1) to clear the lowest set 1-bit in O(set bits) time.',
  $dsa$[{"title":"Cancel paired duplicates with XOR","detail":"XOR is commutative and associative, so XORing every element cancels all pairs to 0.","visual":"4 ^ 1 ^ 2 ^ 1 ^ 2  =  4 ^ (1^1) ^ (2^2)  =  4"},{"title":"Count set bits with n & (n - 1) or DP","detail":"Clearing the lowest 1-bit repeatedly counts bits fast; dp[i] = dp[i >> 1] + (i & 1) counts bits for 0..n in O(n)."}]$dsa$::jsonb,
  $dsa$["x ^ x = 0 and x ^ 0 = x.","n & (n - 1) drops the lowest set bit.","(mask >> i) & 1 checks whether bit i is on."]$dsa$::jsonb,
  $dsa$["Operator precedence bugs: bitwise &, |, ^ have LOWER precedence than == in Python/JS/C++—always wrap bit expressions in parentheses!"]$dsa$::jsonb,
  $dsa${"python":"def single_number(nums: list[int]) -> int:\n    acc = 0\n    for num in nums:\n        acc ^= num\n    return acc\n\ndef hamming_weight(n: int) -> int:\n    bits = 0\n    while n:\n        n &= (n - 1)\n        bits += 1\n    return bits","typescript":"function countBits(n: number): number[] {\n  const dp = new Array<number>(n + 1).fill(0);\n  for (let i = 1; i <= n; i++) {\n    dp[i] = dp[i >> 1] + (i & 1);\n  }\n  return dp;\n}"}$dsa$::jsonb,
  'O(1) to O(n)',
  'O(1)',
  24,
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
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  'segment-trees-and-fenwick',
  'Segment Trees & Fenwick Trees (BIT)',
  'Support BOTH point updates and range sum/min/max queries in O(log n) time.',
  'Plain prefix sums give O(1) range queries but take O(n) to update a value. A Fenwick or Segment Tree stores hierarchical partial sums so updates and queries each touch only O(log n) ancestors.',
  'When an array receives frequent updates interleaved with range queries, Segment Trees store aggregate summaries over halved intervals [l, r] in O(4n) space and handle arbitrary associative operations (sum, min, max) in O(log n). Fenwick Trees (Binary Indexed Trees) handle invertible operations like prefix sums even more compactly using i & -i bit jumps in O(n) space.',
  $dsa$[{"title":"Fenwick Tree bit jumps via i & -i","detail":"Add delta along i += (i & -i) for updates, and accumulate prefix sums backward along i -= (i & -i) for queries (1-indexed).","visual":"Query prefix(7): idx 7 -> 6 -> 4 -> 0 (3 steps!)"},{"title":"Segment Tree recursive or iterative bottom-up","detail":"Leaves sit at indices [n..2n-1] in iterative segment trees; parents store tree[i] = tree[2*i] + tree[2*i+1]."}]$dsa$::jsonb,
  $dsa$["Both updates and range queries run in O(log n).","Fenwick Tree is shorter and lighter for sums; Segment Tree generalizes to range min/max and lazy propagation."]$dsa$::jsonb,
  $dsa$["Using 0-based indexing in a Fenwick Tree (always 1-index Fenwick arrays because 0 & -0 == 0 loops forever!)."]$dsa$::jsonb,
  $dsa${"python":"class FenwickTree:\n    def __init__(self, nums: list[int]) -> None:\n        self.n = len(nums)\n        self.nums = [0] * self.n\n        self.bit = [0] * (self.n + 1)\n        for i, val in enumerate(nums):\n            self.update(i, val)\n\n    def update(self, index: int, val: int) -> None:\n        delta = val - self.nums[index]\n        self.nums[index] = val\n        i = index + 1\n        while i <= self.n:\n            self.bit[i] += delta\n            i += i & -i\n\n    def prefix_sum(self, index: int) -> int:\n        total = 0\n        i = index + 1\n        while i > 0:\n            total += self.bit[i]\n            i -= i & -i\n        return total\n\n    def sum_range(self, left: int, right: int) -> int:\n        return self.prefix_sum(right) - (self.prefix_sum(left - 1) if left > 0 else 0)","typescript":"class SegmentTree {\n  private n: number;\n  private tree: number[];\n  constructor(nums: number[]) {\n    this.n = nums.length;\n    this.tree = new Array(2 * this.n).fill(0);\n    for (let i = 0; i < this.n; i++) this.tree[this.n + i] = nums[i];\n    for (let i = this.n - 1; i > 0; i--) {\n      this.tree[i] = this.tree[2 * i] + this.tree[2 * i + 1];\n    }\n  }\n  update(index: number, val: number): void {\n    let pos = index + this.n;\n    this.tree[pos] = val;\n    while (pos > 1) {\n      pos >>= 1;\n      this.tree[pos] = this.tree[2 * pos] + this.tree[2 * pos + 1];\n    }\n  }\n  sumRange(left: number, right: number): number {\n    let l = left + this.n, r = right + this.n, sum = 0;\n    while (l <= r) {\n      if ((l & 1) === 1) sum += this.tree[l++];\n      if ((r & 1) === 0) sum += this.tree[r--];\n      l >>= 1; r >>= 1;\n    }\n    return sum;\n  }\n}"}$dsa$::jsonb,
  'O(log n) update & query',
  'O(n)',
  25,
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
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  'advanced-graph-algorithms',
  'Advanced Graph Algorithms: MST & Bellman-Ford',
  'Connect all nodes at minimum cost with Prim/Kruskal MST and relax bounded-hop or negative-edge shortest paths with Bellman-Ford.',
  'To wire every city with fiber at minimum cost (MST), keep picking the cheapest cable that connects two previously disconnected regions. For Bellman-Ford with at most K stops, relax all edges wave-by-wave using a copy of the previous wave''s distances.',
  'Minimum Spanning Tree algorithms (Kruskal using sorting + Union-Find, or Prim using a Min Heap) connect V vertices with V - 1 edges of minimal total weight. Bellman-Ford handles graphs with negative weights or strict hop limits (at most K stops) by relaxing edges in K + 1 iterative rounds.',
  $dsa$[{"title":"Kruskal's MST with Union-Find","detail":"Sort edges by weight ascending and greedily union(u, v) whenever find(u) != find(v) until V - 1 edges are added."},{"title":"Snapshot distances in K-Stop Bellman-Ford","detail":"Copy dist -> nextDist before each relaxation wave so one round never chains multiple edges in the same stop count.","visual":"Wave k: nextDist[v] = min(nextDist[v], dist[u] + w)  # read ONLY from dist!"}]$dsa$::jsonb,
  $dsa$["Kruskal's runs in O(E log E); Prim's runs in O(E log V).","Bellman-Ford runs in O(K · E) or O(V · E) and detects negative cycles."]$dsa$::jsonb,
  $dsa$["Updating dist in-place inside Bellman-Ford when constrained to at most K stops (allows extra hops within one round)."]$dsa$::jsonb,
  $dsa${"python":"def find_cheapest_price(n: int, flights: list[list[int]], src: int, dst: int, k: int) -> int:\n    dist = [float(\"inf\")] * n\n    dist[src] = 0\n    for _ in range(k + 1):\n        nxt = dist.copy()\n        for u, v, price in flights:\n            if dist[u] != float(\"inf\") and dist[u] + price < nxt[v]:\n                nxt[v] = dist[u] + price\n        dist = nxt\n    return -1 if dist[dst] == float(\"inf\") else int(dist[dst])","typescript":"function findCheapestPrice(\n  n: number,\n  flights: number[][],\n  src: number,\n  dst: number,\n  k: number\n): number {\n  let dist = new Array(n).fill(Infinity);\n  dist[src] = 0;\n  for (let stop = 0; stop <= k; stop++) {\n    const next = [...dist];\n    for (const [u, v, w] of flights) {\n      if (dist[u] !== Infinity && dist[u] + w < next[v]) {\n        next[v] = dist[u] + w;\n      }\n    }\n    dist = next;\n  }\n  return dist[dst] === Infinity ? -1 : dist[dst];\n}"}$dsa$::jsonb,
  'O(E log E) MST / O(K·E) BF',
  'O(V + E)',
  26,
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

-- 3. Recommended LeetCode Questions
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, order_index, estimated_minutes,
  why_recommended, beginner_hint, expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  (select id from public.concepts where slug = 'big-o-notation'),
  'concatenation-of-array',
  1929,
  'Concatenation of Array',
  'easy',
  'https://leetcode.com/problems/concatenation-of-array/',
  'Single-Pass Indexing',
  1,
  10,
  'Warm-up exercise practicing O(n) loop indexing and array memory allocation.',
  'Allocate an array of length 2 * n and set ans[i] = ans[i + n] = nums[i] in one pass.',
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
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  (select id from public.concepts where slug = 'recursion-and-call-stack'),
  'fibonacci-number',
  509,
  'Fibonacci Number',
  'easy',
  'https://leetcode.com/problems/fibonacci-number/',
  'Recursion & Memoization',
  2,
  15,
  'Contrasts O(2ⁿ) naive recursion against O(n) memoized or iterative state—making Big-O tangible immediately.',
  'Start with base cases n <= 1 -> return n, then compare recursive memoization vs two running variables.',
  'O(n)',
  'O(1)',
  ARRAY['recursion', 'memoization', 'math']::text[]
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'running-sum-of-1d-array',
  1480,
  'Running Sum of 1d Array',
  'easy',
  'https://leetcode.com/problems/running-sum-of-1d-array/',
  'Prefix Sum',
  3,
  15,
  'Introduces cumulative prefix sums in one linear pass without nested summation.',
  'Carry runningTotal forward and add nums[i] at each step instead of summing from index 0 repeatedly.',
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'two-sum-ii-input-array-is-sorted',
  167,
  'Two Sum II - Input Array Is Sorted',
  'medium',
  'https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/',
  'Converging Two Pointers',
  4,
  20,
  'Demonstrates how sorted order lets left/right pointers find pairs in O(1) space.',
  'If numbers[left] + numbers[right] < target, move left++; if greater, move right--.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'two-pointers']::text[]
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  '3sum',
  15,
  '3Sum',
  'medium',
  'https://leetcode.com/problems/3sum/',
  'Sort + Two Pointers + Dedup',
  5,
  35,
  'Extends sorted two pointers to triplets while teaching duplicate skipping.',
  'Sort first, fix i (skipping duplicate nums[i]), and scan left = i + 1, right = n - 1.',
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'container-with-most-water',
  11,
  'Container With Most Water',
  'medium',
  'https://leetcode.com/problems/container-with-most-water/',
  'Greedy Shrinking Bounds',
  6,
  25,
  'Builds proof intuition for why stepping inward from the shorter wall is always safe.',
  'Area = min(h[L], h[R]) * (R - L). Advance whichever wall is shorter.',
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'trapping-rain-water',
  42,
  'Trapping Rain Water',
  'hard',
  'https://leetcode.com/problems/trapping-rain-water/',
  'Two-Pointer Prefix Bounds',
  7,
  40,
  'Signature Hard milestone unifying prefix/suffix max intuition with O(1)-space converging pointers.',
  'Maintain leftMax and rightMax; always process and advance the side with the smaller max.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'two-pointers', 'stack']::text[]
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'best-time-to-buy-and-sell-stock',
  121,
  'Best Time to Buy and Sell Stock',
  'easy',
  'https://leetcode.com/problems/best-time-to-buy-and-sell-stock/',
  'Sliding Buy-Sell Window',
  8,
  20,
  'Gentle entry into Sliding Window by updating your buy pointer whenever a cheaper price appears.',
  'Track minPrice seen so far and update maxProfit = max(maxProfit, price - minPrice).',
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'longest-substring-without-repeating-characters',
  3,
  'Longest Substring Without Repeating Characters',
  'medium',
  'https://leetcode.com/problems/longest-substring-without-repeating-characters/',
  'Variable Sliding Window',
  9,
  30,
  'Canonical variable-length sliding window pattern: expand right, shrink left until valid.',
  'Keep a Set of characters in [left..right]. While s[right] is already in the Set, delete s[left] and increment left.',
  'O(n)',
  'O(min(n, m))',
  ARRAY['sliding-window', 'string', 'hash-table']::text[]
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
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'longest-repeating-character-replacement',
  424,
  'Longest Repeating Character Replacement',
  'medium',
  'https://leetcode.com/problems/longest-repeating-character-replacement/',
  'Window Frequency Invariant',
  10,
  35,
  'Deepens Sliding Window by validating windows via (length - maxFreq <= k).',
  'Track character frequencies inside the window. If (right - left + 1) - maxFreq > k, shrink left.',
  'O(n)',
  'O(1) alphabet',
  ARRAY['sliding-window', 'string']::text[]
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
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'valid-anagram',
  242,
  'Valid Anagram',
  'easy',
  'https://leetcode.com/problems/valid-anagram/',
  'Character Frequency Counting',
  11,
  15,
  'Establishes fixed-alphabet frequency counting in O(n) time instead of O(n log n) sorting.',
  'Increment 26-slot counts for s and decrement for t; verify all counts end at zero.',
  'O(n)',
  'O(1) alphabet',
  ARRAY['string', 'counting', 'hash-table']::text[]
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
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'valid-palindrome',
  125,
  'Valid Palindrome',
  'easy',
  'https://leetcode.com/problems/valid-palindrome/',
  'Alphanumeric Two Pointers',
  12,
  20,
  'Clean string palindrome verification without allocating filtered or reversed string copies.',
  'Move left and right inward, skipping non-alphanumeric characters, and compare lowercased characters.',
  'O(n)',
  'O(1)',
  ARRAY['string', 'two-pointers']::text[]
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
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'group-anagrams',
  49,
  'Group Anagrams',
  'medium',
  'https://leetcode.com/problems/group-anagrams/',
  'Canonical String Signature',
  13,
  25,
  'Builds directly on Valid Anagram by grouping words sharing the same character count signature.',
  'Convert each word''s 26-letter count array into a map key and append the word to that group.',
  'O(n · k)',
  'O(n · k)',
  ARRAY['string', 'hash-table']::text[]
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
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'minimum-window-substring',
  76,
  'Minimum Window Substring',
  'hard',
  'https://leetcode.com/problems/minimum-window-substring/',
  'Shrink-to-Minimum Substring',
  14,
  45,
  'Capstone string frequency + sliding window problem requiring exact matched-character counting.',
  'Track how many distinct required characters have met their target count; shrink left while all targets remain satisfied.',
  'O(n + m)',
  'O(m)',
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
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'contains-duplicate',
  217,
  'Contains Duplicate',
  'easy',
  'https://leetcode.com/problems/contains-duplicate/',
  'Hash Set Membership',
  15,
  15,
  'Cleanest Hash Set problem demonstrating O(1) average duplicate checks.',
  'Keep a Set of seen numbers and return true if num is already present.',
  'O(n)',
  'O(n)',
  ARRAY['hash-table', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'two-sum',
  1,
  'Two Sum',
  'easy',
  'https://leetcode.com/problems/two-sum/',
  'Complement Hash Map',
  16,
  20,
  'The essential Hash Map complement lookup pattern used across dozens of interview questions.',
  'Look up target - nums[i] in your value->index map before inserting nums[i].',
  'O(n)',
  'O(n)',
  ARRAY['hash-table', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'top-k-frequent-elements',
  347,
  'Top K Frequent Elements',
  'medium',
  'https://leetcode.com/problems/top-k-frequent-elements/',
  'Frequency Map + Bucket Sort',
  17,
  30,
  'Pairs a frequency map with frequency buckets to beat O(n log n) sorting.',
  'Count frequencies first, then place numbers into buckets[freq] and collect k items from highest frequency down.',
  'O(n)',
  'O(n)',
  ARRAY['hash-table', 'bucket-sort']::text[]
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
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'longest-consecutive-sequence',
  128,
  'Longest Consecutive Sequence',
  'medium',
  'https://leetcode.com/problems/longest-consecutive-sequence/',
  'Set Boundary Detection',
  18,
  30,
  'Shows how a Hash Set achieves O(n) streak counting by starting runs only at sequence beginnings.',
  'Put all numbers in a Set. Only expand num, num+1, num+2... if (num - 1) is NOT in the Set.',
  'O(n)',
  'O(n)',
  ARRAY['hash-table', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'sorting-algorithms'),
  'merge-sorted-array',
  88,
  'Merge Sorted Array',
  'easy',
  'https://leetcode.com/problems/merge-sorted-array/',
  'Backward Two-Array Merge',
  19,
  20,
  'Reinforces the exact merge step at the heart of Merge Sort without extra allocation.',
  'Fill nums1 from the back (index m + n - 1) by comparing the largest remaining elements of nums1 and nums2.',
  'O(m + n)',
  'O(1)',
  ARRAY['sorting', 'two-pointers', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'sorting-algorithms'),
  'sort-colors',
  75,
  'Sort Colors',
  'medium',
  'https://leetcode.com/problems/sort-colors/',
  '3-Way Quicksort Partition',
  20,
  25,
  'Teaches Dijkstra''s Dutch National Flag 3-way partition—the key partitioning trick behind Quicksort with duplicates.',
  'Keep low, mid, high pointers. Swap 0s to low (advance both low and mid) and 2s to high (decrement high without advancing mid).',
  'O(n)',
  'O(1)',
  ARRAY['sorting', 'two-pointers', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'sorting-algorithms'),
  'sort-an-array',
  912,
  'Sort an Array',
  'medium',
  'https://leetcode.com/problems/sort-an-array/',
  'Merge Sort / Heap Sort',
  21,
  30,
  'Implement your own O(n log n) sorting algorithm cleanly without relying on built-in .sort().',
  'Implement Merge Sort to guarantee O(n log n) worst-case runtime (unrandomized Quicksort hits O(n²) on adversarial tests).',
  'O(n log n)',
  'O(n)',
  ARRAY['sorting', 'divide-and-conquer', 'merge-sort']::text[]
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'binary-search',
  704,
  'Binary Search',
  'easy',
  'https://leetcode.com/problems/binary-search/',
  'Standard Binary Search',
  22,
  15,
  'Lock in clean inclusive bounds [left, right] before tackling boundary and rotated variations.',
  'While left <= right, compute mid = left + floor((right - left)/2) and discard half the range.',
  'O(log n)',
  'O(1)',
  ARRAY['binary-search', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'find-first-and-last-position-of-element-in-sorted-array',
  34,
  'Find First and Last Position of Element in Sorted Array',
  'medium',
  'https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/',
  'Left & Right Boundary Search',
  23,
  25,
  'Teaches finding lower and upper boundaries when duplicates exist instead of stopping at the first match.',
  'Run binary search twice: when nums[mid] == target, record ans = mid and keep searching left (for first) or right (for last).',
  'O(log n)',
  'O(1)',
  ARRAY['binary-search', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'search-in-rotated-sorted-array',
  33,
  'Search in Rotated Sorted Array',
  'medium',
  'https://leetcode.com/problems/search-in-rotated-sorted-array/',
  'Rotated Half Identification',
  24,
  35,
  'Shows that one side of mid is always sorted—letting you check if target lies inside it.',
  'If nums[left] <= nums[mid], left side is sorted; check if target sits in [nums[left], nums[mid]].',
  'O(log n)',
  'O(1)',
  ARRAY['binary-search', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'koko-eating-bananas',
  875,
  'Koko Eating Bananas',
  'medium',
  'https://leetcode.com/problems/koko-eating-bananas/',
  'Binary Search on Answer Space',
  25,
  35,
  'Essential pattern where you binary search a monotonic answer range [1..max(piles)] using a feasibility helper.',
  'Write canFinish(speed) summing ceil(p / speed); binary search the smallest speed where totalHours <= h.',
  'O(n log maxPile)',
  'O(1)',
  ARRAY['binary-search', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'reverse-linked-list',
  206,
  'Reverse Linked List',
  'easy',
  'https://leetcode.com/problems/reverse-linked-list/',
  'In-Place Pointer Reversal',
  26,
  20,
  'Core pointer manipulation skill: saving next before setting curr.next = prev.',
  'Track prev = null and curr = head; save nxt = curr.next, reverse curr.next = prev, and advance both.',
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
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'merge-two-sorted-lists',
  21,
  'Merge Two Sorted Lists',
  'easy',
  'https://leetcode.com/problems/merge-two-sorted-lists/',
  'Dummy Head Stitching',
  27,
  20,
  'Introduces dummy sentinel nodes to merge sorted linked nodes cleanly.',
  'Attach whichever of list1 or list2 has smaller val onto tail.next, advance, and return dummy.next.',
  'O(n + m)',
  'O(1)',
  ARRAY['linked-list']::text[]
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
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'linked-list-cycle',
  141,
  'Linked List Cycle',
  'easy',
  'https://leetcode.com/problems/linked-list-cycle/',
  'Floyd''s Fast & Slow Pointers',
  28,
  20,
  'Classic O(1)-space cycle detection using 1x slow and 2x fast pointers.',
  'Loop while fast and fast.next exist; if slow === fast after stepping, return true.',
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
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'reorder-list',
  143,
  'Reorder List',
  'medium',
  'https://leetcode.com/problems/reorder-list/',
  'Midpoint + Reverse + Merge',
  29,
  35,
  'Combines midpoint finding, second-half reversal, and alternating list merging in one problem.',
  'Find middle with fast/slow, cut and reverse the second half, then weave nodes alternately.',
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
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'valid-parentheses',
  20,
  'Valid Parentheses',
  'easy',
  'https://leetcode.com/problems/valid-parentheses/',
  'Bracket Matching Stack',
  30,
  20,
  'Foundational LIFO stack exercise for balanced nesting.',
  'Push openers; on closer, ensure stack is non-empty and top matches the expected opener.',
  'O(n)',
  'O(n)',
  ARRAY['stack', 'string']::text[]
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
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'min-stack',
  155,
  'Min Stack',
  'medium',
  'https://leetcode.com/problems/min-stack/',
  'Augmented Stack State',
  31,
  25,
  'Shows how pairing each pushed element with minSoFar enables O(1) getMin().',
  'Store [val, min(val, currentMin)] tuples or keep a parallel minStack.',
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
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'daily-temperatures',
  739,
  'Daily Temperatures',
  'medium',
  'https://leetcode.com/problems/daily-temperatures/',
  'Monotonic Decreasing Stack',
  32,
  30,
  'Introduces Monotonic Stacks for answering Next Greater Element queries in O(n).',
  'Store unresolved day indices on the stack; pop whenever a warmer temperature arrives and set i - prev.',
  'O(n)',
  'O(n)',
  ARRAY['stack', 'monotonic-stack', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'queues'),
  (select id from public.concepts where slug = 'queues-and-monotonic-deque'),
  'number-of-recent-calls',
  933,
  'Number of Recent Calls',
  'easy',
  'https://leetcode.com/problems/number-of-recent-calls/',
  'FIFO Time-Window Queue',
  33,
  15,
  'Clean warm-up for FIFO event queues: enqueue new timestamps and evict expired ones older than t - 3000.',
  'Push timestamp t onto the queue, then pop from the front while front < t - 3000.',
  'O(1) amortized',
  'O(W)',
  ARRAY['queue', 'design', 'data-stream']::text[]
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
  (select id from public.roadmap_stages where slug = 'queues'),
  (select id from public.concepts where slug = 'queues-and-monotonic-deque'),
  'sliding-window-maximum',
  239,
  'Sliding Window Maximum',
  'hard',
  'https://leetcode.com/problems/sliding-window-maximum/',
  'Monotonic Decreasing Deque',
  34,
  40,
  'Iconic Monotonic Queue milestone combining deque front expiry with back domination eviction.',
  'Keep candidate indices in decreasing value order in a deque: pop front if <= i - k, pop back while nums[back] <= nums[i].',
  'O(n)',
  'O(k)',
  ARRAY['queue', 'deque', 'sliding-window']::text[]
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
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'subsets',
  78,
  'Subsets',
  'medium',
  'https://leetcode.com/problems/subsets/',
  'Include/Exclude Decision Tree',
  35,
  25,
  'Purest Backtracking template teaching Choose, Explore, and Unchoose with path copying.',
  'Record [...path] on entry, loop i from start to n - 1, push nums[i], recurse i + 1, and pop.',
  'O(n · 2ⁿ)',
  'O(n)',
  ARRAY['backtracking', 'recursion']::text[]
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
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'combination-sum',
  39,
  'Combination Sum',
  'medium',
  'https://leetcode.com/problems/combination-sum/',
  'Unbounded Candidate Search',
  36,
  30,
  'Teaches pruning branches when remaining < 0 and reusing index j without duplicate combinations.',
  'Recurse with start index j (allowing reuse of candidates[j]) and target - candidates[j].',
  'O(2^(T/M))',
  'O(T/M)',
  ARRAY['backtracking', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'permutations',
  46,
  'Permutations',
  'medium',
  'https://leetcode.com/problems/permutations/',
  'Used-Tracking Permutations',
  37,
  25,
  'Contrasts order-sensitive permutations against combinations using a boolean used[] array.',
  'Loop 0..n-1; if !used[i], set used[i]=true, push nums[i], recurse, then undo both.',
  'O(n · n!)',
  'O(n)',
  ARRAY['backtracking', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'invert-binary-tree',
  226,
  'Invert Binary Tree',
  'easy',
  'https://leetcode.com/problems/invert-binary-tree/',
  'Recursive Tree Transform',
  38,
  15,
  'Clean first tree recursion swapping left and right subtrees symmetrically.',
  'If root is null return null; swap root.left and root.right and invert both children.',
  'O(n)',
  'O(h)',
  ARRAY['tree', 'dfs']::text[]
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'maximum-depth-of-binary-tree',
  104,
  'Maximum Depth of Binary Tree',
  'easy',
  'https://leetcode.com/problems/maximum-depth-of-binary-tree/',
  'Bottom-Up Tree Depth',
  39,
  15,
  'Core post-order recursion: return 1 + max(leftDepth, rightDepth) upward.',
  'Empty node returns 0; otherwise 1 + max(depth(left), depth(right)).',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'diameter-of-binary-tree',
  543,
  'Diameter of Binary Tree',
  'easy',
  'https://leetcode.com/problems/diameter-of-binary-tree/',
  'Post-Order Height + Global Max',
  40,
  20,
  'Teaches tracking a global path metric (leftH + rightH) while returning subtree height upward in O(n).',
  'Return 1 + max(left, right) from DFS, and update bestDiameter = max(bestDiameter, left + right) inside every node.',
  'O(n)',
  'O(h)',
  ARRAY['tree', 'dfs']::text[]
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'binary-tree-level-order-traversal',
  102,
  'Binary Tree Level Order Traversal',
  'medium',
  'https://leetcode.com/problems/binary-tree-level-order-traversal/',
  'Queue Level-Order BFS',
  41,
  25,
  'Establishes level-by-level tree BFS by snapshotting queue size per wave.',
  'Capture levelSize = q.length before iterating that level''s nodes and enqueuing children.',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'validate-binary-search-tree',
  98,
  'Validate Binary Search Tree',
  'medium',
  'https://leetcode.com/problems/validate-binary-search-tree/',
  'Top-Down Range Bounds',
  42,
  30,
  'Prevents the immediate-child trap by propagating inherited (low, high) BST bounds.',
  'Pass (low, high) bounds down: left child gets (low, root.val); right gets (root.val, high).',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'lowest-common-ancestor-of-a-binary-search-tree',
  235,
  'Lowest Common Ancestor of a Binary Search Tree',
  'medium',
  'https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/',
  'BST Split Point',
  43,
  20,
  'Uses BST ordering to locate the divergence point between p and q in O(1) space.',
  'Walk left if both p,q < curr; walk right if both > curr; otherwise curr is the LCA.',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'kth-smallest-element-in-a-bst',
  230,
  'Kth Smallest Element in a BST',
  'medium',
  'https://leetcode.com/problems/kth-smallest-element-in-a-bst/',
  'BST In-Order Traversal',
  44,
  25,
  'Proves that In-Order traversal visits BST values in ascending sorted order.',
  'Traverse Left -> Node -> Right, decrementing k at each visit; return node.val when k == 0.',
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
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'kth-largest-element-in-a-stream',
  703,
  'Kth Largest Element in a Stream',
  'easy',
  'https://leetcode.com/problems/kth-largest-element-in-a-stream/',
  'Size-K Min Heap',
  45,
  25,
  'Introduces using a Min Heap of size K to keep the Kth largest item always on top.',
  'Push values into a Min Heap and pop whenever size > k; the top is always the Kth largest.',
  'O(log k) per add',
  'O(k)',
  ARRAY['heap', 'design']::text[]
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
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'kth-largest-element-in-an-array',
  215,
  'Kth Largest Element in an Array',
  'medium',
  'https://leetcode.com/problems/kth-largest-element-in-an-array/',
  'Top-K Priority Queue',
  46,
  25,
  'Applies size-k Min Heap selection to static arrays in O(n log k).',
  'Maintain a Min Heap of size k across nums and return heap[0].',
  'O(n log k)',
  'O(k)',
  ARRAY['heap', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'merge-k-sorted-lists',
  23,
  'Merge k Sorted Lists',
  'hard',
  'https://leetcode.com/problems/merge-k-sorted-lists/',
  'K-Way Heap Merge',
  47,
  40,
  'Unites Linked Lists and Heaps in a classic Hard problem to pull the smallest frontier node in O(log k).',
  'Push the head of each non-empty list into a Min Heap keyed by val; pop smallest and push popped.next.',
  'O(N log k)',
  'O(k)',
  ARRAY['heap', 'linked-list']::text[]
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
  48,
  25,
  'Accessible entry into graphs treating a 2D grid as 4-connected nodes.',
  'When you hit ''1'', increment islands and flood-fill all connected ''1''s using DFS or BFS.',
  'O(R · C)',
  'O(R · C)',
  ARRAY['graph', 'dfs', 'bfs', 'grid']::text[]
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
  'Cycle-Safe Clone Map',
  49,
  30,
  'Teaches cycle-safe traversal on arbitrary pointer graphs via an original->clone map.',
  'Keep Map<Node, Node>; if node is already mapped, return the clone immediately to break cycles.',
  'O(V + E)',
  'O(V)',
  ARRAY['graph', 'dfs', 'bfs']::text[]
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
  50,
  30,
  'Shows why Multi-Source BFS models simultaneous waves and minimum elapsed minutes.',
  'Enqueue all initial rotten oranges at minute 0, then spread BFS level-by-level until fresh == 0.',
  'O(R · C)',
  'O(R · C)',
  ARRAY['graph', 'bfs', 'grid']::text[]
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
  51,
  35,
  'Core directed-graph cycle detection & prerequisite ordering via Kahn''s in-degree BFS.',
  'Enqueue nodes with indegree 0, decrement neighbors as you pop, and verify processed == numCourses.',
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
  52,
  40,
  'Classic weighted shortest-path problem implementing Dijkstra with a Min Heap.',
  'Push (0, k) into a Min Heap; pop smallest distance, skip if already settled, and push relaxed neighbors.',
  'O(E log V)',
  'O(V + E)',
  ARRAY['graph', 'dijkstra', 'shortest-path']::text[]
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
  53,
  45,
  'Capstone unweighted shortest-path Hard problem over implicit word-edit edges.',
  'Try replacing each character with ''a''..''z''; if in wordSet, enqueue and remove from wordSet immediately.',
  'O(N · L²)',
  'O(N · L)',
  ARRAY['graph', 'bfs', 'string']::text[]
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
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  (select id from public.concepts where slug = 'disjoint-set-union'),
  'number-of-provinces',
  547,
  'Number of Provinces',
  'medium',
  'https://leetcode.com/problems/number-of-provinces/',
  'Union-Find Components',
  54,
  25,
  'First clean application of Union-Find: start with n components and decrement on every successful union.',
  'Loop over isConnected[i][j] == 1 for j > i; whenever union(i, j) merges two separate roots, decrement provinces.',
  'O(n² · α(n))',
  'O(n)',
  ARRAY['union-find', 'graph']::text[]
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
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  (select id from public.concepts where slug = 'disjoint-set-union'),
  'redundant-connection',
  684,
  'Redundant Connection',
  'medium',
  'https://leetcode.com/problems/redundant-connection/',
  'Undirected Cycle Detection (DSU)',
  55,
  25,
  'Demonstrates DSU''s signature use case: detecting the exact edge that creates a cycle in an undirected graph.',
  'Process edges one by one; the first edge [u, v] where find(u) == find(v) is the redundant cycle edge.',
  'O(n · α(n))',
  'O(n)',
  ARRAY['union-find', 'graph']::text[]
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
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'maximum-subarray',
  53,
  'Maximum Subarray',
  'medium',
  'https://leetcode.com/problems/maximum-subarray/',
  'Kadane''s Greedy Scan',
  56,
  25,
  'Kadane''s algorithm greedily drops any negative running prefix in O(n) time and O(1) space.',
  'At each element, decide curr = max(num, curr + num) and update best = max(best, curr).',
  'O(n)',
  'O(1)',
  ARRAY['greedy', 'array', 'dynamic-programming']::text[]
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
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'jump-game',
  55,
  'Jump Game',
  'medium',
  'https://leetcode.com/problems/jump-game/',
  'Furthest Reachable Index',
  57,
  25,
  'Shows how maintaining a single greedy reachability frontier replaces O(n²) DP.',
  'Track maxReach. If i > maxReach return false; otherwise update maxReach = max(maxReach, i + nums[i]).',
  'O(n)',
  'O(1)',
  ARRAY['greedy', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'merge-intervals',
  56,
  'Merge Intervals',
  'medium',
  'https://leetcode.com/problems/merge-intervals/',
  'Sorted Interval Merging',
  58,
  25,
  'Foundational interval problem: sort by start time and merge adjacent overlaps.',
  'Sort intervals by start; if next.start <= lastMerged.end, set lastMerged.end = max(lastMerged.end, next.end).',
  'O(n log n)',
  'O(n)',
  ARRAY['greedy', 'intervals', 'sorting']::text[]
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
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'non-overlapping-intervals',
  435,
  'Non-overlapping Intervals',
  'medium',
  'https://leetcode.com/problems/non-overlapping-intervals/',
  'Interval Scheduling (End-Time Sort)',
  59,
  30,
  'Classic greedy interval scheduling proof: always keep the interval that finishes earliest.',
  'Sort by end time ascending; if an interval starts before prevEnd, increment removals (implicitly discarding the one ending later).',
  'O(n log n)',
  'O(1) extra',
  ARRAY['greedy', 'intervals', 'sorting']::text[]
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
  60,
  15,
  'First DP problem moving from memoized recurrence to O(1)-space tabulation.',
  'ways[i] = ways[i - 1] + ways[i - 2]; only the last two states are needed.',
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
  61,
  25,
  'Essential include-or-skip transition dp[i] = max(dp[i-1], nums[i] + dp[i-2]).',
  'Maintain rob1 (up to i-2) and rob2 (up to i-1); update next = max(rob2, nums[i] + rob1).',
  'O(n)',
  'O(1)',
  ARRAY['dynamic-programming', 'array']::text[]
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
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'coin-change',
  322,
  'Coin Change',
  'medium',
  'https://leetcode.com/problems/coin-change/',
  'Unbounded Knapsack DP',
  62,
  35,
  'Teaches bottom-up unbounded knapsack over target amounts 0..amount.',
  'Set dp[0] = 0 and dp[1..amount] = Infinity; for each a, try every coin <= a.',
  'O(amount · coins)',
  'O(amount)',
  ARRAY['dynamic-programming', 'knapsack']::text[]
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
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'partition-equal-subset-sum',
  416,
  'Partition Equal Subset Sum',
  'medium',
  'https://leetcode.com/problems/partition-equal-subset-sum/',
  '0/1 Knapsack Subset Sum',
  63,
  35,
  'Teaches classic 0/1 Knapsack boolean reachability where each item can be picked at most once.',
  'If total sum is odd return false; otherwise check if a subset sums to total / 2 by iterating target downward.',
  'O(n · sum)',
  'O(sum)',
  ARRAY['dynamic-programming', 'knapsack']::text[]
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
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'longest-common-subsequence',
  1143,
  'Longest Common Subsequence',
  'medium',
  'https://leetcode.com/problems/longest-common-subsequence/',
  '2D Subsequence DP',
  64,
  35,
  'Foundational 2D grid DP pattern for string alignment and subsequence comparison.',
  'If text1[i-1] == text2[j-1], take 1 + dp[i-1][j-1]; else max(dp[i-1][j], dp[i][j-1]).',
  'O(m · n)',
  'O(m · n)',
  ARRAY['dynamic-programming', 'string']::text[]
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
  (select id from public.roadmap_stages where slug = 'tries'),
  (select id from public.concepts where slug = 'tries-prefix-trees'),
  'implement-trie-prefix-tree',
  208,
  'Implement Trie (Prefix Tree)',
  'medium',
  'https://leetcode.com/problems/implement-trie-prefix-tree/',
  'Prefix Tree Implementation',
  65,
  25,
  'Core data-structure implementation problem establishing TrieNode children and isEnd flags.',
  'Each TrieNode stores children (dict/map) and isEnd boolean; share a walk(str) helper for search and startsWith.',
  'O(L) per op',
  'O(chars)',
  ARRAY['trie', 'design']::text[]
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
  (select id from public.roadmap_stages where slug = 'tries'),
  (select id from public.concepts where slug = 'tries-prefix-trees'),
  'design-add-and-search-words-data-structure',
  211,
  'Design Add and Search Words Data Structure',
  'medium',
  'https://leetcode.com/problems/design-add-and-search-words-data-structure/',
  'Trie + Wildcard DFS',
  66,
  30,
  'Combines Trie traversal with recursive DFS backtracking whenever a ''.'' wildcard appears.',
  'Write dfs(index, node): on ''.'', recurse across every child in node.children.values().',
  'O(L) exact / O(26^dots)',
  'O(chars)',
  ARRAY['trie', 'dfs', 'design']::text[]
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
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  (select id from public.concepts where slug = 'bit-manipulation'),
  'single-number',
  136,
  'Single Number',
  'easy',
  'https://leetcode.com/problems/single-number/',
  'XOR Pair Cancellation',
  67,
  15,
  'Most intuitive introduction to XOR: pairs cancel to 0, isolating the unique value in O(1) space.',
  'Initialize acc = 0 and XOR every element into acc.',
  'O(n)',
  'O(1)',
  ARRAY['bit-manipulation', 'array']::text[]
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
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  (select id from public.concepts where slug = 'bit-manipulation'),
  'number-of-1-bits',
  191,
  'Number of 1 Bits',
  'easy',
  'https://leetcode.com/problems/number-of-1-bits/',
  'Kernighan Bit Clearing',
  68,
  15,
  'Teaches n &= (n - 1) to jump directly across set 1-bits without checking zero bits.',
  'Loop while n > 0: do n = n & (n - 1) and increment bitCount.',
  'O(1) 32-bit',
  'O(1)',
  ARRAY['bit-manipulation']::text[]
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
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  (select id from public.concepts where slug = 'bit-manipulation'),
  'counting-bits',
  338,
  'Counting Bits',
  'easy',
  'https://leetcode.com/problems/counting-bits/',
  'Bitwise DP Shift',
  69,
  20,
  'Combines bit shifts (i >> 1) and parity masking (i & 1) to fill 0..n bit counts in O(n).',
  'dp[i] = dp[i >> 1] + (i & 1) reuses already-computed bit counts.',
  'O(n)',
  'O(n)',
  ARRAY['bit-manipulation', 'dynamic-programming']::text[]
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
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'segment-trees-and-fenwick'),
  'range-sum-query-mutable',
  307,
  'Range Sum Query - Mutable',
  'medium',
  'https://leetcode.com/problems/range-sum-query-mutable/',
  'Fenwick Tree / Segment Tree',
  70,
  40,
  'Canonical problem requiring O(log n) updates AND O(log n) range queries via Fenwick or Segment Tree.',
  'Build a 1-indexed Fenwick Tree (BIT) storing prefix deltas via i += (i & -i), or an iterative 2n Segment Tree.',
  'O(log n) update & query',
  'O(n)',
  ARRAY['segment-tree', 'binary-indexed-tree']::text[]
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
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'advanced-graph-algorithms'),
  'min-cost-to-connect-all-points',
  1584,
  'Min Cost to Connect All Points',
  'medium',
  'https://leetcode.com/problems/min-cost-to-connect-all-points/',
  'Minimum Spanning Tree (Prim / Kruskal)',
  71,
  40,
  'Cleanest Minimum Spanning Tree application connecting 2D points using Prim''s heap or Kruskal''s DSU.',
  'For dense complete graphs, Prim''s algorithm using a Min Heap (or O(n²) array scan) connects all n points cleanly.',
  'O(n² log n) / O(n²)',
  'O(n)',
  ARRAY['graph', 'mst', 'union-find']::text[]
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
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'advanced-graph-algorithms'),
  'cheapest-flights-within-k-stops',
  787,
  'Cheapest Flights Within K Stops',
  'medium',
  'https://leetcode.com/problems/cheapest-flights-within-k-stops/',
  'K-Wave Bellman-Ford',
  72,
  40,
  'Demonstrates where naive Dijkstra fails on hop constraints and Bellman-Ford wave relaxation excels.',
  'Run k + 1 waves relaxing all flights using a snapshot copy of the previous wave''s dist[] array.',
  'O(K · E)',
  'O(V)',
  ARRAY['graph', 'shortest-path', 'bellman-ford']::text[]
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

-- Clean up any deprecated pre-19-topic slugs
delete from public.questions where slug not in ('concatenation-of-array', 'fibonacci-number', 'running-sum-of-1d-array', 'two-sum-ii-input-array-is-sorted', '3sum', 'container-with-most-water', 'trapping-rain-water', 'best-time-to-buy-and-sell-stock', 'longest-substring-without-repeating-characters', 'longest-repeating-character-replacement', 'valid-anagram', 'valid-palindrome', 'group-anagrams', 'minimum-window-substring', 'contains-duplicate', 'two-sum', 'top-k-frequent-elements', 'longest-consecutive-sequence', 'merge-sorted-array', 'sort-colors', 'sort-an-array', 'binary-search', 'find-first-and-last-position-of-element-in-sorted-array', 'search-in-rotated-sorted-array', 'koko-eating-bananas', 'reverse-linked-list', 'merge-two-sorted-lists', 'linked-list-cycle', 'reorder-list', 'valid-parentheses', 'min-stack', 'daily-temperatures', 'number-of-recent-calls', 'sliding-window-maximum', 'subsets', 'combination-sum', 'permutations', 'invert-binary-tree', 'maximum-depth-of-binary-tree', 'diameter-of-binary-tree', 'binary-tree-level-order-traversal', 'validate-binary-search-tree', 'lowest-common-ancestor-of-a-binary-search-tree', 'kth-smallest-element-in-a-bst', 'kth-largest-element-in-a-stream', 'kth-largest-element-in-an-array', 'merge-k-sorted-lists', 'number-of-islands', 'clone-graph', 'rotting-oranges', 'course-schedule', 'network-delay-time', 'word-ladder', 'number-of-provinces', 'redundant-connection', 'maximum-subarray', 'jump-game', 'merge-intervals', 'non-overlapping-intervals', 'climbing-stairs', 'house-robber', 'coin-change', 'partition-equal-subset-sum', 'longest-common-subsequence', 'implement-trie-prefix-tree', 'design-add-and-search-words-data-structure', 'single-number', 'number-of-1-bits', 'counting-bits', 'range-sum-query-mutable', 'min-cost-to-connect-all-points', 'cheapest-flights-within-k-stops');
delete from public.concepts where slug not in ('big-o-notation', 'recursion-and-call-stack', 'arrays-and-memory', 'two-pointers-pattern', 'sliding-window-pattern', 'strings-patterns', 'hash-maps-and-sets', 'sorting-algorithms', 'binary-search-pattern', 'linked-lists-fast-slow', 'stacks-and-monotonic-stack', 'queues-and-monotonic-deque', 'backtracking-decision-trees', 'binary-trees-dfs-bfs', 'binary-search-trees', 'heaps-and-priority-queues', 'graphs-bfs-dfs', 'topological-sort-and-union-find', 'disjoint-set-union', 'greedy-algorithms', 'dynamic-programming-1d-2d', 'knapsack-and-subsequences', 'tries-prefix-trees', 'bit-manipulation', 'segment-trees-and-fenwick', 'advanced-graph-algorithms');
delete from public.roadmap_stages where slug not in ('fundamentals', 'arrays', 'strings', 'hashing', 'sorting', 'binary-search', 'linked-lists', 'stacks', 'queues', 'recursion-backtracking', 'trees', 'heaps', 'graphs', 'disjoint-set-union', 'greedy-algorithms', 'dynamic-programming', 'tries', 'bit-manipulation', 'advanced-topics');

commit;

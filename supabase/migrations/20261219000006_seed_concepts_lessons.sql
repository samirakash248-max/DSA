-- DSA Path: Full 19-Topic + 26-Concept Lesson Seed
begin;

update public.questions set order_index = order_index + 10000 where order_index < 10000;
update public.concepts set order_index = order_index + 10000 where order_index < 10000;
update public.roadmap_stages set order_index = order_index + 10000 where order_index < 10000;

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

update public.roadmap_stages set prerequisite_stage_id = null where slug = 'fundamentals';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals') where slug = 'arrays';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays') where slug = 'strings';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays') where slug = 'hashing';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals') where slug = 'sorting';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'sorting') where slug = 'binary-search';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays') where slug = 'linked-lists';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'arrays') where slug = 'stacks';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'stacks') where slug = 'queues';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals') where slug = 'recursion-backtracking';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'recursion-backtracking') where slug = 'trees';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees') where slug = 'heaps';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees') where slug = 'graphs';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'graphs') where slug = 'disjoint-set-union';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'sorting') where slug = 'greedy-algorithms';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'recursion-backtracking') where slug = 'dynamic-programming';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees') where slug = 'tries';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'fundamentals') where slug = 'bit-manipulation';
update public.roadmap_stages set prerequisite_stage_id = (select id from public.roadmap_stages where slug = 'trees') where slug = 'advanced-topics';

insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  'big-o-notation',
  'Big-O Time & Space Complexity',
  'Foundations',
  'Measure how an algorithm''s operations and extra memory scale as input size n grows.',
  'Big-O describes the shape of growth, not stopwatch milliseconds—doubling n doubles O(n) work, barely changes O(log n), and quadruples O(n²).',
  'Big-O notation expresses the worst-case upper bound on the number of steps (time) and extra memory (space) an algorithm needs relative to input size n, ignoring constant multipliers.',
  'LeetCode constraints like n <= 10⁵ immediately tell you whether an O(n²) nested loop will Time Limit Exceed (TLE) before you waste time coding it.',
  $dsa${"title":"Checking if an array contains any duplicate","input":"nums = [4, 7, 2, 7]","trace":["Start with seen = {} (empty set).","Read 4 -> not in seen -> seen = {4}.","Read 7 -> not in seen -> seen = {4, 7}.","Read 2 -> not in seen -> seen = {4, 7, 2}.","Read 7 -> already in seen -> return True immediately!"],"output":"True (in 4 steps -> O(n) time, O(n) space)"}$dsa$::jsonb,
  $dsa$["Always check input size n in the problem constraints before picking an approach.","n <= 10³ allows O(n²); n <= 10⁵ usually needs O(n log n) or O(n); n <= 20 hints at O(2ⁿ) backtracking."]$dsa$::jsonb,
  'big_o',
  $dsa$[{"title":"Count dominant loops relative to n","detail":"One loop over n items is O(n). A loop nested inside another over n items is O(n²)."},{"title":"Drop constants and smaller terms","detail":"Two separate O(n) passes (2n) simplify to O(n); O(n² + n) simplifies to O(n²)."},{"title":"Count extra memory allocations","detail":"New arrays, hash sets, and recursive call stack depth count toward space complexity."}]$dsa$::jsonb,
  $dsa$["O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ).","Always inspect constraints first to pick a passing complexity."]$dsa$::jsonb,
  $dsa$["Using `x in list` or slicing `nums[i:j]` inside a loop without noticing it adds an extra O(n) factor.","Forgetting that recursion uses O(depth) stack memory."]$dsa$::jsonb,
  $dsa${"python":"def has_duplicate(nums: list[int]) -> bool:\n    seen: set[int] = set()\n    for num in nums:       # Runs at most n times -> O(n)\n        if num in seen:    # Set lookup is O(1) on average\n            return True\n        seen.add(num)\n    return False"}$dsa$::jsonb,
  'O(1) to O(2ⁿ)',
  'O(1) to O(n)',
  1,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  'recursion-and-call-stack',
  'Recursion Basics & The Call Stack',
  'Foundations',
  'Solve problems by delegating smaller versions of the same task until reaching a base case.',
  'Each recursive call pauses the current function on a stack of sticky notes, solves a smaller subproblem, and resumes when the note below returns.',
  'Recursion is a function calling itself on a strictly smaller input until it hits a base case that returns directly without further calls.',
  'Trees, backtracking, divide-and-conquer sorting, and graph traversals are naturally nested—recursion expresses them in a few clean lines instead of manual stacks.',
  $dsa${"title":"Tracing factorial(3) on the call stack","input":"n = 3","trace":["factorial(3) waits for 3 * factorial(2)","factorial(2) waits for 2 * factorial(1)","factorial(1) hits base case -> returns 1","factorial(2) resumes -> returns 2 * 1 = 2","factorial(3) resumes -> returns 3 * 2 = 6"],"output":"6"}$dsa$::jsonb,
  $dsa$["The problem can be broken into smaller self-similar subproblems (trees, subsets, Fibonacci).","Problem constraints mention nested structures or recursive definitions."]$dsa$::jsonb,
  'recursion_stack',
  $dsa$[{"title":"Define the base case first","detail":"Decide the simplest input (such as n <= 1 or node is None) that returns an answer directly."},{"title":"Make progress toward the base case","detail":"Each call must pass a smaller argument (n - 1, node.left, left + 1) so it eventually terminates."},{"title":"Combine the returned results","detail":"Use the subproblem return values to build the current call's answer."}]$dsa$::jsonb,
  $dsa$["Every active recursive call occupies a frame on the call stack (O(depth) space).","Branching recursion without caching repeats work exponentially (O(2ⁿ))."]$dsa$::jsonb,
  $dsa$["Forgetting the base case, causing RecursionError / stack overflow.","Recomputing identical recursive states (e.g., naive fib(n - 1) + fib(n - 2)) instead of caching."]$dsa$::jsonb,
  $dsa${"python":"def fib(n: int, memo: dict[int, int] | None = None) -> int:\n    if memo is None:\n        memo = {}\n    if n <= 1:                 # Base case\n        return n\n    if n in memo:              # Reuse cached subproblem\n        return memo[n]\n    memo[n] = fib(n - 1, memo) + fib(n - 2, memo)\n    return memo[n]"}$dsa$::jsonb,
  'O(n) memoized / O(2ⁿ) uncached',
  'O(n) call stack',
  2,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  'arrays-and-memory',
  'Arrays, Traversal & Prefix Sums',
  'Arrays & Strings',
  'Store items contiguously for O(1) indexing and precompute running totals for instant range sums.',
  'Like numbered lockers side by side: jumping to locker #42 is instant, and subtracting day-4''s total from day-10''s total gives days 5–10 immediately.',
  'An array places elements in adjacent memory slots so reading or writing arr[i] is O(1). A prefix sum array stores cumulative totals up to each index so any subarray sum takes one subtraction.',
  'Prefix sums eliminate repeated inner sum loops, turning O(n²) range-sum checks into O(n) single-pass solutions.',
  $dsa${"title":"Building a running sum array","input":"nums = [2, 5, 1, 3]","trace":["i = 0: total = 0 + 2 = 2  -> ans = [2]","i = 1: total = 2 + 5 = 7  -> ans = [2, 7]","i = 2: total = 7 + 1 = 8  -> ans = [2, 7, 8]","i = 3: total = 8 + 3 = 11 -> ans = [2, 7, 8, 11]"],"output":"[2, 7, 8, 11] (and sum of indices 1..3 is 11 - 2 = 9)"}$dsa$::jsonb,
  $dsa$["The problem asks for multiple subarray sums or cumulative totals across indices.","You need O(1) positional lookups across sequential data."]$dsa$::jsonb,
  'arrays_prefix',
  $dsa$[{"title":"Keep a running total during traversal","detail":"Initialize total = 0 and add nums[i] once per step."},{"title":"Query any slice [l..r] in O(1)","detail":"With prefix[0] = 0 and prefix[i + 1] = prefix[i] + nums[i], sum(l..r) = prefix[r + 1] - prefix[l]."}]$dsa$::jsonb,
  $dsa$["Index access and end-append are O(1) amortized; inserting at index 0 is O(n).","Prefix sums trade O(n) setup for O(1) range sums."]$dsa$::jsonb,
  $dsa$["Using list.pop(0) or list.insert(0, x) in a loop, shifting all elements in O(n) every step.","Off-by-one bugs when subtracting prefix[l - 1] at l == 0."]$dsa$::jsonb,
  $dsa${"python":"def running_sum(nums: list[int]) -> list[int]:\n    ans: list[int] = []\n    total = 0\n    for num in nums:\n        total += num\n        ans.append(total)\n    return ans"}$dsa$::jsonb,
  'O(n) build, O(1) query',
  'O(n)',
  3,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  'two-pointers-pattern',
  'Two Pointers Technique',
  'Arrays & Strings',
  'Move two indices inward or in tandem to replace nested loops in O(1) extra space.',
  'Two people at opposite ends of a sorted shelf looking for two books summing to $20 step left when the pair is too pricey or right when it''s too cheap.',
  'Two Pointers uses two index variables (often left at 0 and right at n - 1) that advance based on a clear comparison rule until they meet.',
  'Turns O(n²) pair searches on sorted arrays and palindrome checks into O(n) time while using O(1) extra memory.',
  $dsa${"title":"Sorted Two Sum for target = 9","input":"numbers = [1, 2, 4, 7, 11], target = 9","trace":["L=0 (1), R=4 (11): sum = 12 > 9 -> move R left to 3","L=0 (1), R=3 (7):  sum = 8  < 9 -> move L right to 1","L=1 (2), R=3 (7):  sum = 9 == 9 -> found [2, 4] (1-indexed)"],"output":"[2, 4]"}$dsa$::jsonb,
  $dsa$["Input array is sorted (or sorting is allowed) and you need pairs/triplets matching a target.","Checking palindromes, merging two sorted arrays, or maximizing container area between two boundaries."]$dsa$::jsonb,
  'two_pointers',
  $dsa$[{"title":"Place pointers at starting boundaries","detail":"Set left = 0 and right = len(nums) - 1 for converging scans."},{"title":"Decide which pointer moves","detail":"Compare the pair against the goal and move the pointer that strictly eliminates impossible candidates."},{"title":"Skip duplicates if unique combinations are required","detail":"After finding a valid 3Sum triplet, advance past equal consecutive values."}]$dsa$::jsonb,
  $dsa$["Runs in O(n) time and O(1) extra space on sorted/symmetric inputs.","Always prove why moving one pointer cannot skip a valid answer."]$dsa$::jsonb,
  $dsa$["Using while left <= right when two distinct indices are required (use left < right).","Forgetting to skip consecutive duplicates in 3Sum."]$dsa$::jsonb,
  $dsa${"python":"def two_sum_sorted(numbers: list[int], target: int) -> list[int]:\n    left, right = 0, len(numbers) - 1\n    while left < right:\n        curr = numbers[left] + numbers[right]\n        if curr == target:\n            return [left + 1, right + 1]\n        if curr < target:\n            left += 1\n        else:\n            right -= 1\n    return []"}$dsa$::jsonb,
  'O(n)',
  'O(1)',
  4,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  'sliding-window-pattern',
  'Sliding Window Pattern',
  'Arrays & Strings',
  'Maintain a valid contiguous window [left..right] incrementally in O(n) total time.',
  'Like looking through a train window: as you slide forward, subtract the car leaving the back and add the car entering the front instead of recounting everything.',
  'Sliding Window tracks a contiguous slice [left, right]. Expanding right adds a new item; whenever the window breaks a rule (or satisfies a minimum goal), advancing left restores validity.',
  'Every element enters via right once and leaves via left at most once, turning brute-force O(n²) subarray scans into O(n).',
  $dsa${"title":"Longest substring without repeating characters","input":"s = \"abca\"","trace":["right=0 (\"a\"): window={\"a\"}, best=1","right=1 (\"b\"): window={\"a\",\"b\"}, best=2","right=2 (\"c\"): window={\"a\",\"b\",\"c\"}, best=3","right=3 (\"a\"): duplicate! remove s[0]=\"a\", left=1 -> add \"a\" -> len=3"],"output":"3"}$dsa$::jsonb,
  $dsa$["The problem asks for the longest, shortest, or count of contiguous subarrays or substrings.","Adding elements grows a monotonic quantity (or breaks uniqueness/k-replacements) and shrinking left restores it."]$dsa$::jsonb,
  'sliding_window',
  $dsa$[{"title":"Expand right boundary","detail":"Add nums[right] or s[right] into your window state (set, sum, or frequency dict)."},{"title":"Shrink left while invalid","detail":"While the window constraint is violated, remove s[left] from state and increment left."},{"title":"Update best answer","detail":"Compute current window length with right - left + 1."}]$dsa$::jsonb,
  $dsa$["Window length is always right - left + 1.","Only works on contiguous subarrays/substrings."]$dsa$::jsonb,
  $dsa$["Forgetting to remove s[left] from the window map/set before incrementing left.","Applying positive-only sum sliding window when negative numbers exist."]$dsa$::jsonb,
  $dsa${"python":"def longest_unique_substring(s: str) -> int:\n    window: set[str] = set()\n    left = 0\n    best = 0\n    for right, ch in enumerate(s):\n        while ch in window:\n            window.remove(s[left])\n            left += 1\n        window.add(ch)\n        best = max(best, right - left + 1)\n    return best"}$dsa$::jsonb,
  'O(n)',
  'O(k) window state',
  5,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  'strings-patterns',
  'Strings: Frequency Counting, Palindromes & Anagrams',
  'Arrays & Strings',
  'Compare anagrams by character counts, check palindromes in O(1) space, and build strings cleanly.',
  'Two words are anagrams if dumping their letter tiles onto a table leaves identical piles for ''a'' through ''z''.',
  'Strings are immutable sequences of characters. Counting frequencies with a 26-slot array (or dictionary) and scanning inward with two pointers solves anagram, palindrome, and substring matching problems cleanly.',
  'Frequency counting drops anagram checks from O(n log n) sorting to O(n) time and O(1) fixed-alphabet space.',
  $dsa${"title":"Checking if 'rat' and 'tar' are anagrams","input":"s = \"rat\", t = \"tar\"","trace":["Length check: 3 == 3 -> continue.","Process pairs: (+r, -t), (+a, -a), (+t, -r).","All counts cancel out to 0 -> True!"],"output":"True"}$dsa$::jsonb,
  $dsa$["Problems mention anagrams, character permutations, palindromes, or letter frequencies.","Alphabet is restricted (e.g., lowercase English letters a–z)."]$dsa$::jsonb,
  'strings_freq',
  $dsa$[{"title":"Verify matching lengths early","detail":"Two strings of different lengths can never be anagrams."},{"title":"Count frequencies in a 26-element array or Counter","detail":"Increment for s, decrement for t, or use tuple(counts) as a Hash Map key to group anagrams."}]$dsa$::jsonb,
  $dsa$["Strings are immutable in Python—collect characters in a list and `''.join()` at the end.","Use Two Pointers for O(1)-space palindrome verification."]$dsa$::jsonb,
  $dsa$["Repeatedly doing `res += ch` inside a loop (O(n²) string copying in tight loops).","Forgetting to ignore punctuation or case when Valid Palindrome asks for alphanumeric-only."]$dsa$::jsonb,
  $dsa${"python":"def is_anagram(s: str, t: str) -> bool:\n    if len(s) != len(t):\n        return False\n    counts = [0] * 26\n    for cs, ct in zip(s, t):\n        counts[ord(cs) - ord(\"a\")] += 1\n        counts[ord(ct) - ord(\"a\")] -= 1\n    return all(c == 0 for c in counts)"}$dsa$::jsonb,
  'O(n)',
  'O(1) alphabet',
  6,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  'hash-maps-and-sets',
  'Hash Maps, Hash Sets & Frequency Maps',
  'Hashing & Sorting',
  'Achieve O(1) average lookups for membership checks, complements, and frequency buckets.',
  'Instead of searching every seat in a theater for someone who matches your ticket, ask the check-in desk directly if seat (target - your_value) already arrived.',
  'A Hash Set stores unique items for instant membership testing, while a Hash Map stores key -> value pairs (indices, counts, or grouped lists) in average O(1) time.',
  'Eliminates inner linear scans—turning O(n²) pair lookups and frequency counts into fast O(n) single passes.',
  $dsa${"title":"Two Sum complement lookup","input":"nums = [2, 7, 11], target = 9","trace":["i=0 (2): need 9 - 2 = 7. Not in seen -> seen = {2: 0}.","i=1 (7): need 9 - 7 = 2. Found in seen at index 0! Return [0, 1]."],"output":"[0, 1]"}$dsa$::jsonb,
  $dsa$["Problem asks for duplicates, two numbers summing to target, frequency counts, or O(n) grouping.","Array is unsorted and you can afford O(n) extra memory."]$dsa$::jsonb,
  'hash_map',
  $dsa$[{"title":"Choose Set vs Map","detail":"Use `set` when you only need presence; use `dict` when you need indices or counts."},{"title":"Check complement before inserting","detail":"In Two Sum, look up `target - num` before writing `seen[num] = i` so an element never pairs with itself."}]$dsa$::jsonb,
  $dsa$["Average O(1) lookup, insertion, and deletion.","Immutable keys only in Python dicts/sets (use `tuple`, never `list`)."]$dsa$::jsonb,
  $dsa$["Inserting `nums[i]` into the map before checking `target - nums[i]`.","Trying to hash a mutable `list` as a dictionary key (raises TypeError)."]$dsa$::jsonb,
  $dsa${"python":"def two_sum(nums: list[int], target: int) -> list[int]:\n    seen: dict[int, int] = {}\n    for i, num in enumerate(nums):\n        needed = target - num\n        if needed in seen:\n            return [seen[needed], i]\n        seen[num] = i\n    return []"}$dsa$::jsonb,
  'O(1) avg lookup, O(n) pass',
  'O(n)',
  7,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'sorting'),
  'sorting-algorithms',
  'Sorting: Basic Sorts, Merge Sort & Quicksort',
  'Hashing & Sorting',
  'Compare O(n²) elementary sorts with O(n log n) Merge Sort and in-place Quicksort partitioning.',
  'Merge Sort splits a messy deck down to 1-card piles and zips sorted halves together; Quicksort picks a pivot card, puts smaller cards left and bigger right, and repeats.',
  'Sorting arranges elements in order so duplicates sit next to each other, two pointers apply, and binary search works. Merge Sort guarantees O(n log n) time using O(n) merge memory; randomized Quicksort runs in O(n log n) average time in-place.',
  'Many array, interval, and greedy problems become straightforward once sorted—plus understanding partitioning unlocks Quickselect and 3-way Dutch Flag sorting.',
  $dsa${"title":"Merge Sort trace on [5, 2, 3, 1]","input":"[5, 2, 3, 1]","trace":["Split into [5, 2] and [3, 1]","Split into [5], [2] -> merge -> [2, 5]","Split into [3], [1] -> merge -> [1, 3]","Merge [2, 5] and [1, 3] with two pointers -> [1, 2, 3, 5]"],"output":"[1, 2, 3, 5]"}$dsa$::jsonb,
  $dsa$["Order doesn't need to be preserved by original index and O(n log n) fits constraints.","Intervals need to be merged/scheduled, or values need 3-way in-place partitioning."]$dsa$::jsonb,
  'sorting_merge',
  $dsa$[{"title":"Divide array in half recursively","detail":"Base case: array of length <= 1 is already sorted."},{"title":"Merge two sorted halves","detail":"Compare left[i] and right[j] and append the smaller value first."}]$dsa$::jsonb,
  $dsa$["Merge Sort is stable and guaranteed O(n log n) worst-case.","Unrandomized Quicksort degrades to O(n²) on already-sorted inputs."]$dsa$::jsonb,
  $dsa$["Using deterministic first-element Quicksort pivot on adversarial LeetCode tests.","Forgetting to append remaining elements after one half finishes during merge."]$dsa$::jsonb,
  $dsa${"python":"def merge_sort(nums: list[int]) -> list[int]:\n    if len(nums) <= 1:\n        return nums\n    mid = len(nums) // 2\n    left = merge_sort(nums[:mid])\n    right = merge_sort(nums[mid:])\n    merged: list[int] = []\n    i = j = 0\n    while i < len(left) and j < len(right):\n        if left[i] <= right[j]:\n            merged.append(left[i]); i += 1\n        else:\n            merged.append(right[j]); j += 1\n    merged.extend(left[i:])\n    merged.extend(right[j:])\n    return merged"}$dsa$::jsonb,
  'O(n log n)',
  'O(n) Merge / O(log n) Quick',
  8,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  'binary-search-pattern',
  'Binary Search, Boundaries & Search on Answers',
  'Search & Linked Lists',
  'Cut sorted arrays and monotonic answer ranges in half repeatedly in O(log n).',
  'Opening a dictionary straight to the middle lets you throw away half the pages in a single glance.',
  'Binary Search narrows an inclusive interval [left, right] by comparing the midpoint against a condition. It solves exact lookups, leftmost/rightmost duplicate boundaries, rotated sorted arrays, and monotonic answer optimization.',
  'Searches 1,000,000 sorted items in ~20 comparisons and turns ''minimum valid speed/capacity'' problems into clean yes/no checks.',
  $dsa${"title":"Finding target = 7 in a sorted array","input":"nums = [1, 3, 5, 7, 9], target = 7","trace":["left=0, right=4 -> mid=2 (nums[2]=5 < 7) -> left = 3","left=3, right=4 -> mid=3 (nums[3]=7 == 7) -> return 3"],"output":"Index 3"}$dsa$::jsonb,
  $dsa$["Input is sorted or rotated-sorted and O(log n) time is required.","Problem asks for 'minimum possible maximum' or 'minimum speed/days' where validity is monotonic (False...False, True...True)."]$dsa$::jsonb,
  'binary_search',
  $dsa$[{"title":"Maintain strict inclusive bounds [left, right]","detail":"Loop while left <= right and compute mid = left + (right - left) // 2."},{"title":"Shrink strictly past mid","detail":"Set left = mid + 1 or right = mid - 1. For boundaries, save ans = mid before continuing inward."}]$dsa$::jsonb,
  $dsa$["Always update left = mid + 1 or right = mid - 1 inside `while left <= right`.","For rotated arrays, check which half `[left..mid]` or `[mid..right]` is sorted first."]$dsa$::jsonb,
  $dsa$["Writing `left = mid` or `right = mid` under `while left <= right`, causing an infinite loop.","Using `<` instead of `<=` when comparing `nums[left] <= nums[mid]` in rotated arrays."]$dsa$::jsonb,
  $dsa${"python":"def binary_search(nums: list[int], target: int) -> int:\n    left, right = 0, len(nums) - 1\n    while left <= right:\n        mid = left + (right - left) // 2\n        if nums[mid] == target:\n            return mid\n        if nums[mid] < target:\n            left = mid + 1\n        else:\n            right = mid - 1\n    return -1"}$dsa$::jsonb,
  'O(log n) / O(n log R)',
  'O(1)',
  9,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  'linked-lists-fast-slow',
  'Singly Linked Lists, Reversal & Fast/Slow Pointers',
  'Search & Linked Lists',
  'Rewire node pointers safely using dummy sentinels and Floyd''s Tortoise & Hare pointers.',
  'Think of a scavenger hunt where each clue holds the next address—save the old address before changing where the clue points.',
  'A singly linked list connects nodes via `.next` pointers rather than contiguous memory. Using a dummy head node avoids edge-case head checks when merging, and moving fast (2 steps) with slow (1 step) detects cycles and finds midpoints in O(1) space.',
  'Rewiring links inserts, reverses, and splits sequences in O(1) extra memory without shifting elements.',
  $dsa${"title":"Reversing 1 -> 2 -> 3 -> None","input":"head = 1 -> 2 -> 3 -> None","trace":["prev=None, curr=1: save nxt=2, set 1.next=None, prev=1, curr=2","prev=1, curr=2: save nxt=3, set 2.next=1, prev=2, curr=3","prev=2, curr=3: save nxt=None, set 3.next=2, prev=3, curr=None"],"output":"3 -> 2 -> 1 -> None"}$dsa$::jsonb,
  $dsa$["Input is a ListNode chain requiring reversal, cycle check, midpoint splitting, or merging.","Constraints ask for O(1) extra space on linked structures."]$dsa$::jsonb,
  'linked_list',
  $dsa$[{"title":"Save nxt = curr.next before rewiring","detail":"Never overwrite curr.next until nxt holds the remaining list."},{"title":"Use dummy = ListNode() when building lists","detail":"Append to tail = dummy and return dummy.next at the end."},{"title":"Guard fast and fast.next for 2x pointers","detail":"Run `while fast and fast.next:` so advancing two steps never raises AttributeError."}]$dsa$::jsonb,
  $dsa$["Dummy sentinel nodes eliminate empty-head edge cases.","Fast/Slow pointers locate midpoints and cycles in O(1) space."]$dsa$::jsonb,
  $dsa$["Losing the tail of the list by forgetting `nxt = curr.next`.","Forgetting to set `mid_prev.next = None` when splitting a list, creating an infinite cycle."]$dsa$::jsonb,
  $dsa${"python":"def reverse_list(head):\n    prev, curr = None, head\n    while curr:\n        nxt = curr.next\n        curr.next = prev\n        prev, curr = curr, nxt\n    return prev"}$dsa$::jsonb,
  'O(n)',
  'O(1)',
  10,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  'stacks-and-monotonic-stack',
  'Stacks, Parentheses & Monotonic Stacks',
  'Stacks & Queues',
  'Process nested brackets in LIFO order and resolve next-greater queries in O(n).',
  'A stack of plates pops the newest plate first; a monotonic stack pops smaller plates underneath whenever a bigger plate arrives.',
  'A Stack follows Last-In, First-Out (LIFO). Beyond matching parentheses, a Monotonic Stack keeps waiting indices in sorted order—whenever a new element breaks that order, waiting indices pop and resolve in O(n) total time.',
  'Replaces O(n²) ''look ahead for the next warmer/larger bar'' scans with a single linear pass.',
  $dsa${"title":"Daily Temperatures on [73, 74, 71, 75]","input":"temps = [73, 74, 71, 75]","trace":["i=0 (73): push 0 -> stack=[0]","i=1 (74): 74 > 73 -> pop 0, ans[0]=1-0=1 -> push 1 -> stack=[1]","i=2 (71): 71 <= 74 -> push 2 -> stack=[1, 2]","i=3 (75): pops 2 (ans[2]=1), pops 1 (ans[1]=2) -> push 3"],"output":"[1, 2, 1, 0]"}$dsa$::jsonb,
  $dsa$["Matching nested brackets, parsing expressions, or tracking undo history.","Finding the 'next greater', 'next warmer', or 'previous smaller' element."]$dsa$::jsonb,
  'stack_lifo',
  $dsa$[{"title":"Store indices rather than values in Monotonic Stack","detail":"Indices let you look up temps[idx] AND compute index distance i - idx."},{"title":"Pop while current breaks monotonic order","detail":"Each index enters and leaves the stack at most once -> O(n) total."}]$dsa$::jsonb,
  $dsa$["Stack push/pop are O(1); monotonic stack total work is O(n).","In Valid Parentheses, always check `return not stack` at the end."]$dsa$::jsonb,
  $dsa$["Popping or indexing `stack[-1]` without checking `if stack:` first.","Returning True when leftover unclosed brackets remain on the stack."]$dsa$::jsonb,
  $dsa${"python":"def daily_temperatures(temps: list[int]) -> list[int]:\n    ans = [0] * len(temps)\n    stack: list[int] = []  # Indices waiting for a warmer day\n    for i, t in enumerate(temps):\n        while stack and t > temps[stack[-1]]:\n            prev = stack.pop()\n            ans[prev] = i - prev\n        stack.append(i)\n    return ans"}$dsa$::jsonb,
  'O(n)',
  'O(n)',
  11,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'queues'),
  'queues-and-monotonic-deque',
  'Queues, Deques & Monotonic Queues',
  'Stacks & Queues',
  'Manage FIFO event windows and track sliding-window maximums in O(n) using a deque.',
  'Like a line at a ticket window—front leaves first. A Monotonic Deque also kicks out weaker older candidates from the back when a stronger newcomer enters.',
  'A Queue enforces First-In, First-Out (FIFO). Python''s `collections.deque` supports O(1) append and pop at both ends. A Monotonic Decreasing Deque keeps sliding-window candidate indices sorted so `dq[0]` is always the current window''s maximum.',
  'Powers Breadth-First Search, sliding rate limiters, and solves Sliding Window Maximum in O(n) instead of O(n · k).',
  $dsa${"title":"Sliding Window Maximum (k = 3) on [1, 3, -1, -3, 5]","input":"nums = [1, 3, -1, -3, 5], k = 3","trace":["i=0 (1): dq=[0]","i=1 (3): 3>=1 pop 0, dq=[1]","i=2 (-1): dq=[1, 2] -> window [1,3,-1] max=nums[1]=3","i=3 (-3): dq=[1, 2, 3] -> window [3,-1,-3] max=nums[1]=3","i=4 (5): pop expired 1, pop 3,2 (<5), dq=[4] -> max=nums[4]=5"],"output":"[3, 3, 5]"}$dsa$::jsonb,
  $dsa$["Level-by-level traversal (BFS) or expiring time-window streams (last 3000ms).","Need the maximum or minimum of every fixed-size sliding window in O(n)."]$dsa$::jsonb,
  'queue_deque',
  $dsa$[{"title":"Expire out-of-window index from the front","detail":"If `dq and dq[0] <= i - k`, call `dq.popleft()`."},{"title":"Maintain descending order from the back","detail":"Pop `dq[-1]` while `nums[dq[-1]] <= nums[i]`, then append `i`."}]$dsa$::jsonb,
  $dsa$["Use `collections.deque` for O(1) `popleft()`—never `list.pop(0)`.","Store indices in monotonic deques so window expiration is exact."]$dsa$::jsonb,
  $dsa$["Using `list.pop(0)` in Python (O(n) shift per step).","Recording outputs before `i >= k - 1` when the first window isn't full yet."]$dsa$::jsonb,
  $dsa${"python":"from collections import deque\n\ndef max_sliding_window(nums: list[int], k: int) -> list[int]:\n    dq: deque[int] = deque()\n    res: list[int] = []\n    for i, num in enumerate(nums):\n        if dq and dq[0] <= i - k:\n            dq.popleft()\n        while dq and nums[dq[-1]] <= num:\n            dq.pop()\n        dq.append(i)\n        if i >= k - 1:\n            res.append(nums[dq[0]])\n    return res"}$dsa$::jsonb,
  'O(n)',
  'O(k)',
  12,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  'backtracking-decision-trees',
  'Recursion & Backtracking: Subsets, Permutations & Combinations',
  'Trees & Heaps',
  'Explore all valid choices systematically using the Choose -> Explore -> Unchoose template.',
  'Walk a maze with chalk: step down a branch (Choose), explore it (Explore), and erase your step back to the junction (Unchoose) before trying the next door.',
  'Backtracking runs DFS over an implicit decision tree of partial solutions. When a partial path violates constraints, prune early. Passing a `start` index prevents duplicate subsets/combinations, while a `used` boolean list orders permutations.',
  'Provides one reusable 10-line template that solves subsets, combinations, permutations, N-Queens, and word search.',
  $dsa${"title":"Generating all subsets of [1, 2]","input":"nums = [1, 2]","trace":["dfs(start=0): save []","Choose 1 -> dfs(1): save [1]","Choose 2 -> dfs(2): save [1, 2] -> Unchoose 2","Back at start=0 -> Unchoose 1 -> Choose 2 -> dfs(2): save [2]"],"output":"[[], [1], [1, 2], [2]]"}$dsa$::jsonb,
  $dsa$["Problem asks for 'all possible subsets / combinations / permutations / valid arrangements'.","Input constraint n is small (typically n <= 15 or n <= 20)."]$dsa$::jsonb,
  'backtracking_tree',
  $dsa$[{"title":"Draw the choice at each level","detail":"Loop `i in range(start, n)` for combinations/subsets, or `0..n-1` with `used[i]` for permutations."},{"title":"Copy path on capture and undo after recurse","detail":"Call `res.append(path.copy())`, then `path.pop()` after the recursive call returns."}]$dsa$::jsonb,
  $dsa$["Always append `path.copy()`—never the mutable `path` reference.","Sort candidates when pruning duplicates or stopping early when `remaining < 0`."]$dsa$::jsonb,
  $dsa$["Doing `res.append(path)` instead of `res.append(path.copy())`, leaving empty lists at the end.","Forgetting to undo `path.pop()` or `used[i] = False`."]$dsa$::jsonb,
  $dsa${"python":"def subsets(nums: list[int]) -> list[list[int]]:\n    res: list[list[int]] = []\n    path: list[int] = []\n\n    def dfs(start: int) -> None:\n        res.append(path.copy())\n        for i in range(start, len(nums)):\n            path.append(nums[i])   # Choose\n            dfs(i + 1)             # Explore\n            path.pop()             # Unchoose\n\n    dfs(0)\n    return res"}$dsa$::jsonb,
  'O(n · 2ⁿ) / O(n · n!)',
  'O(n) stack',
  13,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  'binary-trees-dfs-bfs',
  'Binary Trees: Traversals, Depth & Diameter',
  'Trees & Heaps',
  'Navigate trees recursively with DFS (Pre/In/Post-order) or level-by-level with Queue BFS.',
  'DFS dives down one lineage to the leaves before backtracking; BFS sweeps horizontally across each generation level by level.',
  'Each binary tree node has at most two children (`left` and `right`). Post-order DFS computes child heights bottom-up so parent nodes derive both max depth (`1 + max(L, R)`) and diameter (`max(L + R)`) in one O(n) pass. BFS uses a queue and snapshots `len(q)` per level.',
  'Hierarchical data—DOM trees, file systems, ASTs, and decision structures—depend on clean DFS/BFS traversals.',
  $dsa${"title":"Computing depth and diameter on [1 -> (2, 3), 2 -> (4, 5)]","input":"root = 1, left = 2 (children 4, 5), right = 3","trace":["Leaves 4, 5, 3 each have depth 1.","Node 2: left=1, right=1 -> candidate diameter=2, returns depth=2.","Node 1: left=2, right=1 -> candidate diameter=2+1=3, returns depth=3."],"output":"Max Depth = 3, Diameter = 3 edges"}$dsa$::jsonb,
  $dsa$["Problem involves TreeNode with left/right pointers asking for depth, diameter, symmetry, or paths.","Asked for level-by-level grouping or minimum depth -> use Queue BFS."]$dsa$::jsonb,
  'binary_tree',
  $dsa$[{"title":"Choose DFS vs BFS","detail":"Use recursive DFS for subtree height/diameter; use deque BFS for level order."},{"title":"Return height while updating global diameter","detail":"At each node compute left = depth(node.left), right = depth(node.right), update best = max(best, left + right), and return 1 + max(left, right)."}]$dsa$::jsonb,
  $dsa$["DFS uses O(h) recursion space; BFS uses O(width) queue space.","Bottom-up DFS calculates diameter in O(n) instead of O(n²)."]$dsa$::jsonb,
  $dsa$["Recomputing height inside every node for Diameter, making runtime O(n²).","Forgetting `len(q)` snapshot before looping over a BFS level."]$dsa$::jsonb,
  $dsa${"python":"def diameter_of_binary_tree(root) -> int:\n    best = 0\n\n    def depth(node) -> int:\n        nonlocal best\n        if not node:\n            return 0\n        left = depth(node.left)\n        right = depth(node.right)\n        best = max(best, left + right)\n        return 1 + max(left, right)\n\n    depth(root)\n    return best"}$dsa$::jsonb,
  'O(n)',
  'O(h) DFS / O(n) BFS',
  14,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  'binary-search-trees',
  'Binary Search Trees (BST)',
  'Trees & Heaps',
  'Use strict ancestor bounds (low, high) and sorted In-Order traversals on BSTs.',
  'A BST freezes Binary Search into tree pointers—every left descendant is strictly smaller and every right descendant is strictly larger.',
  'In a valid BST, every value in the entire left subtree must be `< node.val`, and every value in the entire right subtree must be `> node.val`. Passing `(low, high)` bounds down validates this invariant, while In-Order traversal visits values in ascending order.',
  'Enables O(h) search, LCA lookup without parent pointers, and O(h + k) Kth-smallest queries without sorting.',
  $dsa${"title":"Validating root=5, left=1, right=4","input":"5 -> (left: 1, right: 4)","trace":["Root 5 checked in (-inf, +inf) -> valid.","Left child 1 checked in (-inf, 5) -> valid.","Right child 4 checked in (5, +inf) -> 4 <= 5 -> invalid!"],"output":"False"}$dsa$::jsonb,
  $dsa$["Problem specifies a Binary Search Tree (BST) rather than a general binary tree.","Asked for Kth smallest element, BST validation, or Lowest Common Ancestor in a BST."]$dsa$::jsonb,
  'bst',
  $dsa$[{"title":"Pass inherited (low, high) bounds top-down","detail":"Left child narrows `high = node.val`; right child narrows `low = node.val`."},{"title":"Walk In-Order (Left -> Node -> Right) for sorted order","detail":"Stop as soon as k nodes have been visited for Kth Smallest."}]$dsa$::jsonb,
  $dsa$["In-Order traversal of any BST produces sorted ascending values.","LCA in a BST is simply the first node where p and q split sides."]$dsa$::jsonb,
  $dsa$["Only checking immediate children (`left.val < root.val < right.val`) misses invalid deep grandchildren."]$dsa$::jsonb,
  $dsa${"python":"def is_valid_bst(root, low=float(\"-inf\"), high=float(\"inf\")) -> bool:\n    if not root:\n        return True\n    if not (low < root.val < high):\n        return False\n    return (\n        is_valid_bst(root.left, low, root.val)\n        and is_valid_bst(root.right, root.val, high)\n    )"}$dsa$::jsonb,
  'O(h) search / O(n) validate',
  'O(h)',
  15,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'heaps'),
  'heaps-and-priority-queues',
  'Heaps, Priority Queues & Top-K Problems',
  'Trees & Heaps',
  'Peek the smallest or largest item in O(1) and push/pop priorities in O(log k).',
  'To track the top 3 marathon times without storing everyone, keep a 3-slot Min Heap and evict the slowest of the 3 whenever a faster runner crosses.',
  'A Binary Heap is a complete tree stored in an array where parents are smaller than children (Min Heap). Maintaining a Min Heap of size K gives the Kth Largest element at `heap[0]` in O(n log k) time.',
  'Powers Top-K streaming queries, K-way list merges, task scheduling, and Dijkstra''s shortest path.',
  $dsa${"title":"Finding 3rd largest in stream [4, 5, 8, 2]","input":"nums = [4, 5, 8, 2], k = 3","trace":["Push 4, 5, 8 -> heap=[4, 5, 8] (size 3, top=4)","Push 2 -> heap=[2, 4, 5, 8] (size 4 > 3) -> pop 2 -> heap=[4, 5, 8]","Return heap[0] = 4 (3rd largest!)"],"output":"4"}$dsa$::jsonb,
  $dsa$["Problem asks for Kth largest/smallest, Top-K frequent, median of stream, or merging K sorted lists.","You repeatedly need the current minimum/maximum while inserting dynamically."]$dsa$::jsonb,
  'heap',
  $dsa$[{"title":"Keep heap size capped at k","detail":"Push item with `heappush`; if `len(heap) > k`, call `heappop` to discard the smallest."},{"title":"Negate numbers in Python for a Max Heap","detail":"Python's `heapq` is a Min Heap—push `-x` and negate back on pop when you need largest-first."}]$dsa$::jsonb,
  $dsa$["Top-K Largest uses a size-K Min Heap; Top-K Smallest uses a size-K Max Heap.","Peek O(1), push/pop O(log k), `heapq.heapify` O(n)."]$dsa$::jsonb,
  $dsa$["Using a Max Heap of size n when a size-k Min Heap saves both time and memory.","Forgetting tie-breakers `(val, idx, node)` when pushing custom objects into Python `heapq`."]$dsa$::jsonb,
  $dsa${"python":"import heapq\n\ndef find_kth_largest(nums: list[int], k: int) -> int:\n    min_heap: list[int] = []\n    for num in nums:\n        heapq.heappush(min_heap, num)\n        if len(min_heap) > k:\n            heapq.heappop(min_heap)\n    return min_heap[0]"}$dsa$::jsonb,
  'O(n log k)',
  'O(k)',
  16,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  'graphs-bfs-dfs',
  'Graphs: BFS, DFS & Grid Components',
  'Graphs & DSU',
  'Traverse networks and 2D grids safely without infinite loops using a visited set.',
  'Unlike trees, graphs can loop in circles—always mark a room visited the moment you step toward it so you never walk in circles.',
  'Graphs store vertices and edges as adjacency lists or implicit 2D grids. DFS explores connected components recursively; BFS spreads outward in waves from one or many sources to find shortest unweighted distances.',
  'Models maps, social networks, grids, and state transitions where edges connect arbitrarily.',
  $dsa${"title":"Counting islands on a 2x3 grid","input":"grid = [[\"1\",\"1\",\"0\"], [\"0\",\"0\",\"1\"]]","trace":["(0,0) is '1' -> islands=1 -> DFS sinks (0,0) and (0,1) to '0'","(1,2) is '1' -> islands=2 -> DFS sinks (1,2) to '0'"],"output":"2 islands"}$dsa$::jsonb,
  $dsa$["2D grid flood fill, connected islands, cloning graphs, or shortest steps without edge weights.","Simultaneous spreading from multiple sources (Multi-Source BFS)."]$dsa$::jsonb,
  'graph_bfs_dfs',
  $dsa$[{"title":"Mark visited on enqueue in BFS","detail":"Record a node in `visited` immediately when pushing to the queue—not when popping."},{"title":"Iterate 4 grid directions cleanly","detail":"Loop over `((1,0), (-1,0), (0,1), (0,-1))` and check bounds first."}]$dsa$::jsonb,
  $dsa$["Graph BFS and DFS run in O(V + E) time.","Multi-source BFS enqueues all initial sources at step 0."]$dsa$::jsonb,
  $dsa$["Marking nodes visited on pop instead of push in BFS, causing duplicate queue entries and TLE."]$dsa$::jsonb,
  $dsa${"python":"def num_islands(grid: list[list[str]]) -> int:\n    rows, cols = len(grid), len(grid[0])\n    islands = 0\n\n    def dfs(r: int, c: int) -> None:\n        if r < 0 or c < 0 or r >= rows or c >= cols or grid[r][c] != \"1\":\n            return\n        grid[r][c] = \"0\"\n        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):\n            dfs(r + dr, c + dc)\n\n    for r in range(rows):\n        for c in range(cols):\n            if grid[r][c] == \"1\":\n                islands += 1\n                dfs(r, c)\n    return islands"}$dsa$::jsonb,
  'O(V + E)',
  'O(V)',
  17,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  'topological-sort-and-union-find',
  'Cycle Detection, Topological Sort & Shortest Paths',
  'Graphs & DSU',
  'Order prerequisites with Kahn''s algorithm, detect directed cycles, and run Dijkstra for weighted paths.',
  'Take courses with zero unmet prerequisites first; each finished course reduces waiting neighbors'' prerequisite counts until all unlock—or a cycle gets stuck.',
  'Kahn''s Topological Sort tracks incoming edge counts (`indegree`) in a directed graph: processing fewer than V nodes proves a cycle exists. For weighted graphs with non-negative weights, Dijkstra uses a Min Heap to settle shortest paths greedily.',
  'Solves dependency scheduling, build orders, deadlock detection, and network routing delays.',
  $dsa${"title":"Course Schedule: 2 courses, [1, 0] (0 before 1)","input":"numCourses = 2, prerequisites = [[1, 0]]","trace":["adj[0] = [1], indegree = [0, 1]","Queue starts with [0] (indegree 0)","Pop 0 (taken=1) -> decrement indegree[1] to 0 -> push 1","Pop 1 (taken=2) -> taken == 2 -> True!"],"output":"True"}$dsa$::jsonb,
  $dsa$["Directed dependencies, prerequisites, or 'can finish all tasks' -> Kahn's Topological Sort.","Weighted graph asking for minimum time/cost with positive edge weights -> Dijkstra."]$dsa$::jsonb,
  'topo_sort',
  $dsa$[{"title":"Build adjacency list and indegree counts","detail":"For `[course, prereq]`, add directed edge `prereq -> course` and increment `indegree[course]`."},{"title":"Pop 0-indegree nodes via BFS","detail":"Decrement neighbors' indegree; enqueue any neighbor reaching 0."}]$dsa$::jsonb,
  $dsa$["If processed count < V, the directed graph contains a cycle.","Dijkstra runs in O(E log V) for non-negative weights."]$dsa$::jsonb,
  $dsa$["Reversing edge direction when reading `[course, prereq]` pairs.","Using Dijkstra when edges can have negative weights."]$dsa$::jsonb,
  $dsa${"python":"from collections import deque\n\ndef can_finish(num_courses: int, prerequisites: list[list[int]]) -> bool:\n    adj: list[list[int]] = [[] for _ in range(num_courses)]\n    indegree = [0] * num_courses\n    for course, pre in prerequisites:\n        adj[pre].append(course)\n        indegree[course] += 1\n\n    q = deque([i for i in range(num_courses) if indegree[i] == 0])\n    taken = 0\n    while q:\n        curr = q.popleft()\n        taken += 1\n        for nxt in adj[curr]:\n            indegree[nxt] -= 1\n            if indegree[nxt] == 0:\n                q.append(nxt)\n    return taken == num_courses"}$dsa$::jsonb,
  'O(V + E) / O(E log V)',
  'O(V + E)',
  18,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  'disjoint-set-union',
  'Disjoint Set Union (Union-Find)',
  'Graphs & DSU',
  'Merge groups dynamically and detect undirected cycles in nearly O(1) per operation.',
  'When two companies merge, one CEO reports to the other; path compression lets every worker jump directly to the top CEO next time.',
  'Disjoint Set Union (DSU) maintains disjoint groups using `parent` and `rank` arrays. `find(x)` flattens paths toward the root representative, while `union(a, b)` attaches the shorter tree under the taller one.',
  'Tracks connected components dynamically as edges arrive and flags undirected cycle edges immediately without re-running DFS.',
  $dsa${"title":"Detecting redundant edge in triangle [[1,2],[1,3],[2,3]]","input":"edges = [[1,2], [1,3], [2,3]]","trace":["union(1, 2): roots 1 != 2 -> merge -> parent[2]=1","union(1, 3): roots 1 != 3 -> merge -> parent[3]=1","union(2, 3): find(2)=1 == find(3)=1 -> already connected! Return [2,3]."],"output":"[2, 3]"}$dsa$::jsonb,
  $dsa$["Undirected edges arrive dynamically and you ask 'are A and B connected?' or 'which edge forms a cycle?'.","Counting connected provinces/components or implementing Kruskal's MST."]$dsa$::jsonb,
  'dsu',
  $dsa$[{"title":"Path compression inside find(x)","detail":"Recursively assign `parent[x] = find(parent[x])` when `parent[x] != x`."},{"title":"Union by rank","detail":"Compare roots `ra = find(a)` and `rb = find(b)`. If equal, return False (cycle); else attach smaller rank under larger."}]$dsa$::jsonb,
  $dsa$["Path compression + union by rank runs in amortized O(α(n)) ≈ O(1).","`union(a, b)` returning False detects undirected cycles cleanly."]$dsa$::jsonb,
  $dsa$["Connecting `parent[a] = b` instead of connecting their roots `ra` and `rb`."]$dsa$::jsonb,
  $dsa${"python":"class UnionFind:\n    def __init__(self, n: int) -> None:\n        self.parent = list(range(n))\n        self.rank = [0] * n\n\n    def find(self, x: int) -> int:\n        if self.parent[x] != x:\n            self.parent[x] = self.find(self.parent[x])\n        return self.parent[x]\n\n    def union(self, a: int, b: int) -> bool:\n        ra, rb = self.find(a), self.find(b)\n        if ra == rb:\n            return False\n        if self.rank[ra] < self.rank[rb]:\n            ra, rb = rb, ra\n        self.parent[rb] = ra\n        if self.rank[ra] == self.rank[rb]:\n            self.rank[ra] += 1\n        return True"}$dsa$::jsonb,
  'O(α(n)) ≈ O(1) per op',
  'O(n)',
  19,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  'greedy-algorithms',
  'Greedy Choices & Interval Scheduling',
  'DP & Greedy',
  'Pick the locally best option (such as earliest ending interval) when no future trade-off can beat it.',
  'To fit the most meetings into one room, always pick the meeting that finishes earliest so the room opens up as soon as possible.',
  'Greedy algorithms commit to the best immediate choice without backtracking. Sorting intervals by start handles merging overlaps, sorting by end maximizes non-overlapping intervals, and Kadane''s algorithm discards negative subarray prefixes.',
  'Achieves O(n) or O(n log n) solutions without building a full Dynamic Programming table.',
  $dsa${"title":"Maximum Subarray (Kadane's) on [-2, 1, -3, 4, -1, 2]","input":"nums = [-2, 1, -3, 4, -1, 2]","trace":["-2 -> curr=-2, best=-2","1  -> curr=max(1, -2+1)=1, best=1 (dropped negative prefix!)","-3 -> curr=-2, best=1","4  -> curr=4, best=4","-1 -> curr=3, best=4; then 2 -> curr=5, best=5"],"output":"5 (subarray [4, -1, 2])"}$dsa$::jsonb,
  $dsa$["Intervals problem (merge, schedule, remove minimum overlaps) after sorting by start or end.","Optimization where discarding a worse prefix strictly helps (Kadane's, Jump Game reachability)."]$dsa$::jsonb,
  'greedy_intervals',
  $dsa$[{"title":"Choose the right interval sort key","detail":"Sort by `start` to merge overlaps; sort by `end` when picking non-overlapping intervals."},{"title":"Sanity-check with a small counterexample","detail":"Verify whether an early greedy choice could block a better later combination (if yes, use DP instead)."}]$dsa$::jsonb,
  $dsa$["Kadane's resets `curr = max(num, curr + num)` in O(1) space.","Interval scheduling sorts by finish time ascending."]$dsa$::jsonb,
  $dsa$["Sorting by start time instead of end time on Non-overlapping Intervals."]$dsa$::jsonb,
  $dsa${"python":"def max_subarray(nums: list[int]) -> int:\n    curr = best = nums[0]\n    for num in nums[1:]:\n        curr = max(num, curr + num)\n        best = max(best, curr)\n    return best"}$dsa$::jsonb,
  'O(n) / O(n log n)',
  'O(1) to O(n)',
  20,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'dynamic-programming-1d-2d',
  'Dynamic Programming: Memoization, Tabulation, 1D & 2D',
  'DP & Greedy',
  'Save answers to overlapping subproblems instead of recomputing them exponentially.',
  'If someone asks for 1+1+1+1+1 (=5) and then writes ''+ 1'', you remember 5 and say 6 instead of recounting from scratch.',
  'Dynamic Programming applies when optimal answers build from optimal sub-answers that overlap repeatedly. Define what `dp[i]` means in plain words, write the recurrence transition and base cases, then compute top-down (memoization) or bottom-up (tabulation).',
  'Reduces exponential O(2ⁿ) recursive searches down to fast polynomial O(n) or O(n²) table scans.',
  $dsa${"title":"House Robber on [2, 7, 9, 3]","input":"nums = [2, 7, 9, 3]","trace":["Start: rob1=0, rob2=0","House 2: next=max(2+0, 0)=2  -> rob1=0, rob2=2","House 7: next=max(7+0, 2)=7  -> rob1=2, rob2=7","House 9: next=max(9+2, 7)=11 -> rob1=7, rob2=11","House 3: next=max(3+7, 11)=11 -> return 11"],"output":"11 (houses 2 + 9)"}$dsa$::jsonb,
  $dsa$["Asked for 'number of ways', 'minimum/maximum cost', or 'can we reach target' where greedy counterexamples fail.","Choices at index i depend on solutions at i - 1, i - 2, or two string prefixes (i, j)."]$dsa$::jsonb,
  'dp_table',
  $dsa$[{"title":"Write the state definition first","detail":"Example: `dp[i]` = max loot considering houses `0..i`."},{"title":"Write transition and base case","detail":"`dp[i] = max(dp[i-1], nums[i] + dp[i-2])` (skip vs rob)."},{"title":"Compress memory when possible","detail":"When `dp[i]` only reads `i-1` and `i-2`, keep two variables (`rob1, rob2`) in O(1) space."}]$dsa$::jsonb,
  $dsa$["Top-Down = Recursion + Cache; Bottom-Up = Loop filling table.","Never code loops before stating what `dp[state]` represents."]$dsa$::jsonb,
  $dsa$["Allocating size n instead of n + 1 when index 0 represents empty input or amount 0."]$dsa$::jsonb,
  $dsa${"python":"def rob(nums: list[int]) -> int:\n    rob1 = rob2 = 0\n    for money in nums:\n        best = max(rob2, money + rob1)\n        rob1, rob2 = rob2, best\n    return rob2"}$dsa$::jsonb,
  'O(n) 1D / O(m·n) 2D',
  'O(1) to O(m·n)',
  21,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'knapsack-and-subsequences',
  'Knapsack & Subsequence DP Patterns',
  'DP & Greedy',
  'Solve subset-sum (0/1 Knapsack), unbounded Coin Change, and 2D Longest Common Subsequence tables.',
  'In 0/1 Knapsack each item is used at most once, so fill capacities backward; in Coin Change coins are unlimited, so fill amounts forward.',
  'Knapsack DP tracks whether/how a target sum is reached using a set of items. 2D Subsequence DP aligns prefixes `s1[:i]` and `s2[:j]` by matching characters (`1 + dp[i-1][j-1]`) or skipping one character (`max(dp[i-1][j], dp[i][j-1])`).',
  'Covers the two largest intermediate DP problem families: target-sum partitions/coins and string similarity.',
  $dsa${"title":"Coin Change for coins = [1, 2, 5], amount = 6","input":"coins = [1, 2, 5], amount = 6","trace":["dp[0]=0; dp[1]=1 (1); dp[2]=1 (2); dp[3]=2 (2+1)","dp[4]=2 (2+2); dp[5]=1 (5); dp[6]=min(1+dp[5], 1+dp[4], 1+dp[1]) = 2 (5+1)"],"output":"2 coins"}$dsa$::jsonb,
  $dsa$["Choosing items/coins to hit an exact target sum (0/1 subset vs unlimited reuse).","Comparing two strings for longest common subsequence or edit steps."]$dsa$::jsonb,
  'knapsack',
  $dsa$[{"title":"Pick loop direction carefully for 1D Knapsack","detail":"Iterate `target` downward (`range(target, num - 1, -1)`) for 0/1 Knapsack; upward (`range(coin, amount + 1)`) for Unbounded."},{"title":"Build (m+1) x (n+1) grid for 2D string DP","detail":"Row 0 and column 0 represent empty prefixes initialized to 0."}]$dsa$::jsonb,
  $dsa$["0/1 Knapsack loops capacity backward; Unbounded loops forward.","2D LCS transitions: match -> `1 + diag`, mismatch -> `max(top, left)`."]$dsa$::jsonb,
  $dsa$["Looping capacity forward in 0/1 Knapsack and accidentally reusing the same element multiple times."]$dsa$::jsonb,
  $dsa${"python":"def coin_change(coins: list[int], amount: int) -> int:\n    dp = [amount + 1] * (amount + 1)\n    dp[0] = 0\n    for a in range(1, amount + 1):\n        for coin in coins:\n            if coin <= a:\n                dp[a] = min(dp[a], 1 + dp[a - coin])\n    return -1 if dp[amount] > amount else dp[amount]"}$dsa$::jsonb,
  'O(n · target) / O(m · n)',
  'O(target) / O(m · n)',
  22,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'tries'),
  'tries-prefix-trees',
  'Tries (Prefix Trees)',
  'Specialized & Advanced',
  'Store words character-by-character along tree paths for O(L) prefix search and wildcard lookup.',
  'Share common hallways: ''cat'', ''car'', and ''cart'' all walk down ''c -> a'', with an end-of-word marker wherever a full word finishes.',
  'A Trie stores strings as paths from a root node where each edge represents a character and each node tracks an `is_end` boolean. Inserting or querying a word takes time proportional only to word length L.',
  'Powers autocomplete, prefix matching, wildcard dictionary search, and fast word-board pruning.',
  $dsa${"title":"Inserting 'app' then 'apple', querying startsWith('ap') and search('ap')","input":"insert(\"app\"), insert(\"apple\")","trace":["Walk 'a' -> 'p' -> 'p' (is_end=True) -> 'l' -> 'e' (is_end=True)","startsWith(\"ap\"): reaches \"p\" node -> True","search(\"ap\"): reaches \"p\" node, but is_end is False -> False"],"output":"startsWith=True, search=False"}$dsa$::jsonb,
  $dsa$["Asked to design autocomplete, prefix search, word dictionary with '.' wildcards, or match many words on a grid."]$dsa$::jsonb,
  'trie',
  $dsa$[{"title":"Define TrieNode(children={}, is_end=False)","detail":"Each node maps characters to child TrieNodes."},{"title":"Check is_end only for exact search","detail":"Prefix queries (`startsWith`) return True as soon as all characters exist in the path."}]$dsa$::jsonb,
  $dsa$["Insert, exact search, and prefix search all run in O(L) time.","`is_end` separates complete words from prefixes."]$dsa$::jsonb,
  $dsa$["Forgetting to check `node.is_end` in `search()`, causing prefixes to count as full words."]$dsa$::jsonb,
  $dsa${"python":"class TrieNode:\n    def __init__(self) -> None:\n        self.children: dict[str, TrieNode] = {}\n        self.is_end = False\n\nclass Trie:\n    def __init__(self) -> None:\n        self.root = TrieNode()\n\n    def insert(self, word: str) -> None:\n        node = self.root\n        for ch in word:\n            node = node.children.setdefault(ch, TrieNode())\n        node.is_end = True\n\n    def search(self, word: str) -> bool:\n        node = self._walk(word)\n        return bool(node and node.is_end)\n\n    def startsWith(self, prefix: str) -> bool:\n        return self._walk(prefix) is not None\n\n    def _walk(self, s: str) -> TrieNode | None:\n        node = self.root\n        for ch in s:\n            if ch not in node.children:\n                return None\n            node = node.children[ch]\n        return node"}$dsa$::jsonb,
  'O(L) per operation',
  'O(total chars)',
  23,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  'bit-manipulation',
  'Bit Manipulation & XOR Patterns',
  'Specialized & Advanced',
  'Use XOR cancellation, bit shifts, and n & (n - 1) bit-clearing for O(1)-space solutions.',
  'XOR acts like toggling a light switch twice: flipping the same number twice cancels to 0 (`x ^ x = 0`), leaving any unpaired value alone.',
  'Bitwise operators inspect and manipulate binary bits directly. Essential identities include `x ^ x = 0`, `x ^ 0 = x`, `(n & 1)` for parity, and `n & (n - 1)` to clear the lowest set 1-bit.',
  'Finds unique unpaired elements in O(1) memory, counts bits in O(set bits), and represents small subsets as integer bitmasks.',
  $dsa${"title":"Finding the single unpaired number in [4, 1, 2, 1, 2]","input":"nums = [4, 1, 2, 1, 2]","trace":["0 ^ 4 = 4","4 ^ 1 ^ 2 ^ 1 ^ 2 = 4 ^ (1^1) ^ (2^2) = 4 ^ 0 ^ 0 = 4"],"output":"4"}$dsa$::jsonb,
  $dsa$["Every number appears twice except one (or missing number 0..n), and O(1) space is required.","Counting 1-bits, testing powers of two (`n > 0 and n & (n - 1) == 0`), or bitmask states."]$dsa$::jsonb,
  'bit_ops',
  $dsa$[{"title":"XOR all elements for single-unique tasks","detail":"Start with `acc = 0` and compute `acc ^= num`."},{"title":"Use `n & (n - 1)` to drop the lowest 1-bit","detail":"Each loop iteration strips one set bit until `n == 0`."}]$dsa$::jsonb,
  $dsa$["`x ^ x = 0` and `x ^ 0 = x`.","`n & (n - 1)` clears the lowest set bit."]$dsa$::jsonb,
  $dsa$["Forgetting parentheses around bitwise checks: `n & 1 == 0` parses as `n & (1 == 0)` in Python—write `(n & 1) == 0`!"]$dsa$::jsonb,
  $dsa${"python":"def single_number(nums: list[int]) -> int:\n    acc = 0\n    for num in nums:\n        acc ^= num\n    return acc\n\ndef count_ones(n: int) -> int:\n    count = 0\n    while n:\n        n &= (n - 1)\n        count += 1\n    return count"}$dsa$::jsonb,
  'O(1) to O(n)',
  'O(1)',
  24,
  5
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  'segment-trees-and-fenwick',
  'Segment Trees & Fenwick Trees (BIT)',
  'Specialized & Advanced',
  'Handle both point updates and range sum/min/max queries in O(log n) time.',
  'Plain prefix sums query fast (O(1)) but update slowly (O(n)); Fenwick and Segment Trees store hierarchical partial blocks so both update and query take O(log n).',
  'A Fenwick Tree (Binary Indexed Tree) maintains 1-indexed prefix sums in O(n) space by jumping via lowest set bit `i & -i`. A Segment Tree splits ranges in half recursively in O(4n) space and supports any associative merge (sum, min, max).',
  'Essential whenever an array undergoes dynamic mutations interleaved with range queries.',
  $dsa${"title":"Updating index 1 from 3 -> 5 in [1, 3, 5] and querying sum(0..2)","input":"nums = [1, 3, 5], update(1, 5), sumRange(0, 2)","trace":["Initial sum(0..2) = 9.","delta = 5 - 3 = +2; Fenwick adds +2 at 1-based idx 2 -> idx 4 (if <= n).","sumRange(0, 2) = prefix(3) = bit[3] + bit[2] = 5 + 6 = 11."],"output":"11"}$dsa$::jsonb,
  $dsa$["Array values are updated frequently AND you must query range sums/min/max repeatedly.","Counting inversions or smaller elements after self dynamically."]$dsa$::jsonb,
  'segment_tree',
  $dsa$[{"title":"Keep Fenwick Tree 1-indexed","detail":"Use `i = index + 1` so `i & -i` is never stuck at 0."},{"title":"Propagate updates up (`i += i & -i`), queries down (`i -= i & -i`)","detail":"Each loop takes at most `log2(n)` bit jumps."}]$dsa$::jsonb,
  $dsa$["Both point updates and range queries run in O(log n).","Fenwick Tree is shorter for sums; Segment Tree handles min/max and range updates."]$dsa$::jsonb,
  $dsa$["Using 0-based indexing in a Fenwick Tree (`0 & -0 == 0` loops forever)."]$dsa$::jsonb,
  $dsa${"python":"class FenwickTree:\n    def __init__(self, nums: list[int]) -> None:\n        self.n = len(nums)\n        self.nums = [0] * self.n\n        self.bit = [0] * (self.n + 1)\n        for i, val in enumerate(nums):\n            self.update(i, val)\n\n    def update(self, index: int, val: int) -> None:\n        delta = val - self.nums[index]\n        self.nums[index] = val\n        i = index + 1\n        while i <= self.n:\n            self.bit[i] += delta\n            i += i & -i\n\n    def _prefix(self, index: int) -> int:\n        total = 0\n        i = index + 1\n        while i > 0:\n            total += self.bit[i]\n            i -= i & -i\n        return total\n\n    def sum_range(self, left: int, right: int) -> int:\n        return self._prefix(right) - (self._prefix(left - 1) if left > 0 else 0)"}$dsa$::jsonb,
  'O(log n) update & query',
  'O(n)',
  25,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;
insert into public.concepts (
  stage_id, slug, title, category, summary, intuition, overview, why_useful,
  worked_example, when_to_use, diagram_type,
  walkthrough_steps, key_takeaways, common_pitfalls, code_snippets,
  time_complexity, space_complexity, order_index, read_time_minutes
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  'advanced-graph-algorithms',
  'Advanced Graph Algorithms: MST & Bellman-Ford',
  'Specialized & Advanced',
  'Connect all vertices at minimum cost (Prim/Kruskal MST) and solve K-stop or negative-edge shortest paths (Bellman-Ford).',
  'Minimum Spanning Tree picks the cheapest bridges uniting isolated islands; Bellman-Ford relaxes flight routes wave by wave so a 1-stop round never cheats into 2 stops.',
  'MST algorithms (Prim with a Min Heap or Kruskal with Sorting + Union-Find) connect V nodes using V - 1 minimum-cost edges. Bellman-Ford runs K + 1 relaxation rounds over all edges using a snapshot of the prior round''s distances.',
  'Handles network wiring cost minimization and shortest paths with hop limits or negative edge weights where plain Dijkstra fails.',
  $dsa${"title":"1-stop flight check from 0 -> 2 via 0->1 ($100), 1->2 ($100), 0->2 ($500)","input":"k = 1 stop, src = 0, dst = 2","trace":["Round 0 (0 stops / 1 edge): dist=[0, 100, 500]","Round 1 (1 stop / 2 edges): relax 1->2 from prior dist[1]=100 -> dist[2] = min(500, 100+100) = 200"],"output":"$200"}$dsa$::jsonb,
  $dsa$["'Connect all points/cities with minimum total cost' -> Prim's or Kruskal's MST.","'Cheapest path within at most K stops' or negative edge weights -> Bellman-Ford."]$dsa$::jsonb,
  'mst_bellman',
  $dsa$[{"title":"Copy dist before each Bellman-Ford wave","detail":"Read from `dist` and write into `nxt = dist.copy()` so each round adds at most 1 edge."},{"title":"Choose Prim vs Kruskal for MST","detail":"Use Prim on dense complete graphs (all 2D point pairs); use Kruskal on sparse edge lists."}]$dsa$::jsonb,
  $dsa$["Bellman-Ford snapshot prevents chaining multiple hops in one round.","Prim's and Kruskal's build V - 1 edge Minimum Spanning Trees."]$dsa$::jsonb,
  $dsa$["Modifying `dist` in-place during Bellman-Ford when restricted to K stops."]$dsa$::jsonb,
  $dsa${"python":"def find_cheapest_price(n: int, flights: list[list[int]], src: int, dst: int, k: int) -> int:\n    dist = [float(\"inf\")] * n\n    dist[src] = 0\n    for _ in range(k + 1):\n        nxt = dist.copy()\n        for u, v, price in flights:\n            if dist[u] != float(\"inf\") and dist[u] + price < nxt[v]:\n                nxt[v] = dist[u] + price\n        dist = nxt\n    return -1 if dist[dst] == float(\"inf\") else int(dist[dst])"}$dsa$::jsonb,
  'O(K · E) BF / O(E log E) MST',
  'O(V + E)',
  26,
  6
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  title = excluded.title,
  category = excluded.category,
  summary = excluded.summary,
  intuition = excluded.intuition,
  overview = excluded.overview,
  why_useful = excluded.why_useful,
  worked_example = excluded.worked_example,
  when_to_use = excluded.when_to_use,
  diagram_type = excluded.diagram_type,
  walkthrough_steps = excluded.walkthrough_steps,
  key_takeaways = excluded.key_takeaways,
  common_pitfalls = excluded.common_pitfalls,
  code_snippets = excluded.code_snippets,
  time_complexity = excluded.time_complexity,
  space_complexity = excluded.space_complexity,
  order_index = excluded.order_index,
  read_time_minutes = excluded.read_time_minutes;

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

delete from public.questions where slug not in ('concatenation-of-array', 'fibonacci-number', 'running-sum-of-1d-array', 'two-sum-ii-input-array-is-sorted', '3sum', 'container-with-most-water', 'trapping-rain-water', 'best-time-to-buy-and-sell-stock', 'longest-substring-without-repeating-characters', 'longest-repeating-character-replacement', 'valid-anagram', 'valid-palindrome', 'group-anagrams', 'minimum-window-substring', 'contains-duplicate', 'two-sum', 'top-k-frequent-elements', 'longest-consecutive-sequence', 'merge-sorted-array', 'sort-colors', 'sort-an-array', 'binary-search', 'find-first-and-last-position-of-element-in-sorted-array', 'search-in-rotated-sorted-array', 'koko-eating-bananas', 'reverse-linked-list', 'merge-two-sorted-lists', 'linked-list-cycle', 'reorder-list', 'valid-parentheses', 'min-stack', 'daily-temperatures', 'number-of-recent-calls', 'sliding-window-maximum', 'subsets', 'combination-sum', 'permutations', 'invert-binary-tree', 'maximum-depth-of-binary-tree', 'diameter-of-binary-tree', 'binary-tree-level-order-traversal', 'validate-binary-search-tree', 'lowest-common-ancestor-of-a-binary-search-tree', 'kth-smallest-element-in-a-bst', 'kth-largest-element-in-a-stream', 'kth-largest-element-in-an-array', 'merge-k-sorted-lists', 'number-of-islands', 'clone-graph', 'rotting-oranges', 'course-schedule', 'network-delay-time', 'word-ladder', 'number-of-provinces', 'redundant-connection', 'maximum-subarray', 'jump-game', 'merge-intervals', 'non-overlapping-intervals', 'climbing-stairs', 'house-robber', 'coin-change', 'partition-equal-subset-sum', 'longest-common-subsequence', 'implement-trie-prefix-tree', 'design-add-and-search-words-data-structure', 'single-number', 'number-of-1-bits', 'counting-bits', 'range-sum-query-mutable', 'min-cost-to-connect-all-points', 'cheapest-flights-within-k-stops');
delete from public.concepts where slug not in ('big-o-notation', 'recursion-and-call-stack', 'arrays-and-memory', 'two-pointers-pattern', 'sliding-window-pattern', 'strings-patterns', 'hash-maps-and-sets', 'sorting-algorithms', 'binary-search-pattern', 'linked-lists-fast-slow', 'stacks-and-monotonic-stack', 'queues-and-monotonic-deque', 'backtracking-decision-trees', 'binary-trees-dfs-bfs', 'binary-search-trees', 'heaps-and-priority-queues', 'graphs-bfs-dfs', 'topological-sort-and-union-find', 'disjoint-set-union', 'greedy-algorithms', 'dynamic-programming-1d-2d', 'knapsack-and-subsequences', 'tries-prefix-trees', 'bit-manipulation', 'segment-trees-and-fenwick', 'advanced-graph-algorithms');
delete from public.roadmap_stages where slug not in ('fundamentals', 'arrays', 'strings', 'hashing', 'sorting', 'binary-search', 'linked-lists', 'stacks', 'queues', 'recursion-backtracking', 'trees', 'heaps', 'graphs', 'disjoint-set-union', 'greedy-algorithms', 'dynamic-programming', 'tries', 'bit-manipulation', 'advanced-topics');

commit;

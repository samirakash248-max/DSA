-- DSA Path: Atomic Save RPCs & Expanded Java Curriculum (32 lessons, 171 questions)
-- 1. Adds transactional SECURITY INVOKER RPCs for consistent progress + bookmark + note + activity saves.
-- 2. Adds 6 focused Java concept lessons (preserving all 26 existing slugs & user progress).
-- 3. Updates question-to-concept primary links and adds 5 Hard Trees/DP practice questions.

begin;

-- ---------------------------------------------------------------------------
-- 1. Atomic Save RPC Functions (SECURITY INVOKER — enforces RLS as auth.uid())
-- ---------------------------------------------------------------------------

create or replace function public.save_concept_progress(
  p_slug text,
  p_status text default null,
  p_notes text default null,
  p_bookmarked boolean default null
)
returns public.user_concept_progress
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_concept public.concepts%rowtype;
  v_existing public.user_concept_progress%rowtype;
  v_has_existing boolean := false;
  v_next_status text;
  v_next_notes text;
  v_next_bookmarked boolean;
  v_completed_at timestamptz;
  v_saved public.user_concept_progress%rowtype;
begin
  if v_user_id is null then
    raise exception 'Authentication required.' using errcode = '28000';
  end if;

  select * into v_concept from public.concepts where slug = p_slug;
  if not found then
    raise exception 'Concept not found.' using errcode = 'P0002';
  end if;

  select * into v_existing
  from public.user_concept_progress
  where user_id = v_user_id and concept_id = v_concept.id
  for update;
  v_has_existing := found;

  v_next_status := coalesce(p_status, case when v_has_existing then v_existing.status else 'not_started' end);
  v_next_notes := coalesce(p_notes, case when v_has_existing then v_existing.notes else '' end);
  v_next_bookmarked := coalesce(p_bookmarked, case when v_has_existing then v_existing.bookmarked else false end);
  v_completed_at := case
    when v_next_status = 'completed' then coalesce(case when v_has_existing then v_existing.completed_at else null end, now())
    else null
  end;

  insert into public.user_concept_progress (
    user_id, concept_id, status, notes, bookmarked, completed_at
  )
  values (
    v_user_id, v_concept.id, v_next_status, v_next_notes, v_next_bookmarked, v_completed_at
  )
  on conflict (user_id, concept_id) do update set
    status = excluded.status,
    notes = excluded.notes,
    bookmarked = excluded.bookmarked,
    completed_at = excluded.completed_at
  returning * into v_saved;

  if p_bookmarked is not null then
    if v_next_bookmarked then
      insert into public.user_bookmarks (user_id, concept_id)
      values (v_user_id, v_concept.id)
      on conflict (user_id, concept_id) where concept_id is not null do nothing;
    else
      delete from public.user_bookmarks
      where user_id = v_user_id and concept_id = v_concept.id;
    end if;
  end if;

  if p_notes is not null then
    if length(btrim(v_next_notes)) > 0 then
      insert into public.user_notes (user_id, concept_id, content)
      values (v_user_id, v_concept.id, v_next_notes)
      on conflict (user_id, concept_id) where concept_id is not null do update set
        content = excluded.content;
    else
      delete from public.user_notes
      where user_id = v_user_id and concept_id = v_concept.id;
    end if;
  end if;

  if p_status is not null and p_status <> 'not_started'
     and (not v_has_existing or p_status is distinct from v_existing.status) then
    insert into public.study_activity_logs (
      user_id, activity_date, activity_type, entity_id, entity_title, minutes_spent
    )
    values (
      v_user_id,
      current_date,
      case when p_status = 'completed' then 'concept_completed' else 'concept_started' end,
      v_concept.id,
      v_concept.title,
      case when p_status = 'completed' then v_concept.read_time_minutes else 2 end
    );
  end if;

  return v_saved;
end;
$$;

revoke all on function public.save_concept_progress(text, text, text, boolean) from public, anon;
grant execute on function public.save_concept_progress(text, text, text, boolean) to authenticated;

create or replace function public.save_question_progress(
  p_question_id uuid,
  p_status text default null,
  p_confidence integer default null,
  p_has_confidence boolean default false,
  p_time_spent_minutes integer default null,
  p_increment_attempt boolean default false,
  p_solution_language text default null,
  p_has_solution_language boolean default false,
  p_notes text default null,
  p_bookmarked boolean default null
)
returns public.user_question_progress
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_question public.questions%rowtype;
  v_existing public.user_question_progress%rowtype;
  v_has_existing boolean := false;
  v_prev_status text;
  v_next_status text;
  v_status_changed boolean;
  v_bump_attempt boolean;
  v_delta_minutes integer;
  v_next_attempts integer;
  v_next_minutes integer;
  v_next_confidence integer;
  v_next_language text;
  v_next_notes text;
  v_next_bookmarked boolean;
  v_next_solved_at timestamptz;
  v_next_last_practiced timestamptz;
  v_saved public.user_question_progress%rowtype;
begin
  if v_user_id is null then
    raise exception 'Authentication required.' using errcode = '28000';
  end if;

  select * into v_question from public.questions where id = p_question_id;
  if not found then
    raise exception 'Question not found.' using errcode = 'P0002';
  end if;

  select * into v_existing
  from public.user_question_progress
  where user_id = v_user_id and question_id = v_question.id
  for update;
  v_has_existing := found;

  v_prev_status := case when v_has_existing then v_existing.status else 'todo' end;
  v_next_status := coalesce(p_status, v_prev_status);
  v_status_changed := p_status is not null and p_status <> v_prev_status;
  v_bump_attempt := coalesce(p_increment_attempt, false) or (v_status_changed and v_next_status <> 'todo');
  v_delta_minutes := coalesce(p_time_spent_minutes, 0);
  v_next_attempts := (case when v_has_existing then v_existing.attempts_count else 0 end) + (case when v_bump_attempt then 1 else 0 end);
  v_next_minutes := case
    when p_time_spent_minutes is not null then (case when v_has_existing then v_existing.time_spent_minutes else 0 end) + v_delta_minutes
    else (case when v_has_existing then v_existing.time_spent_minutes else 0 end)
  end;
  v_next_confidence := case
    when p_has_confidence then p_confidence
    when v_has_existing then v_existing.confidence
    else null
  end;
  v_next_language := case
    when p_has_solution_language then p_solution_language
    when v_has_existing then v_existing.solution_language
    else null
  end;
  v_next_notes := coalesce(p_notes, case when v_has_existing then v_existing.notes else '' end);
  v_next_bookmarked := coalesce(p_bookmarked, case when v_has_existing then v_existing.bookmarked else false end);
  v_next_solved_at := case
    when v_next_status = 'solved' then coalesce(case when v_has_existing then v_existing.solved_at else null end, now())
    when v_next_status = 'todo' then null
    else case when v_has_existing then v_existing.solved_at else null end
  end;
  v_next_last_practiced := case
    when v_next_status <> 'todo' or v_delta_minutes > 0 or v_bump_attempt then now()
    else case when v_has_existing then v_existing.last_practiced_at else null end
  end;

  insert into public.user_question_progress (
    user_id, question_id, status, confidence, attempts_count, time_spent_minutes,
    solution_language, notes, bookmarked, last_practiced_at, solved_at
  )
  values (
    v_user_id, v_question.id, v_next_status, v_next_confidence, v_next_attempts, v_next_minutes,
    v_next_language, v_next_notes, v_next_bookmarked, v_next_last_practiced, v_next_solved_at
  )
  on conflict (user_id, question_id) do update set
    status = excluded.status,
    confidence = excluded.confidence,
    attempts_count = excluded.attempts_count,
    time_spent_minutes = excluded.time_spent_minutes,
    solution_language = excluded.solution_language,
    notes = excluded.notes,
    bookmarked = excluded.bookmarked,
    last_practiced_at = excluded.last_practiced_at,
    solved_at = excluded.solved_at
  returning * into v_saved;

  if p_bookmarked is not null then
    if v_next_bookmarked then
      insert into public.user_bookmarks (user_id, question_id)
      values (v_user_id, v_question.id)
      on conflict (user_id, question_id) where question_id is not null do nothing;
    else
      delete from public.user_bookmarks
      where user_id = v_user_id and question_id = v_question.id;
    end if;
  end if;

  if p_notes is not null then
    if length(btrim(v_next_notes)) > 0 then
      insert into public.user_notes (user_id, question_id, content)
      values (v_user_id, v_question.id, v_next_notes)
      on conflict (user_id, question_id) where question_id is not null do update set
        content = excluded.content;
    else
      delete from public.user_notes
      where user_id = v_user_id and question_id = v_question.id;
    end if;
  end if;

  if (v_status_changed and v_next_status <> 'todo') or v_delta_minutes > 0 or coalesce(p_increment_attempt, false) then
    insert into public.study_activity_logs (
      user_id, activity_date, activity_type, entity_id, entity_title, minutes_spent
    )
    values (
      v_user_id,
      current_date,
      case
        when v_next_status = 'solved' then 'question_solved'
        when v_next_status = 'review' then 'question_review'
        else 'question_attempted'
      end,
      v_question.id,
      '#' || v_question.leetcode_number || ' ' || v_question.title,
      case
        when v_delta_minutes > 0 then v_delta_minutes
        when v_next_status = 'solved' then v_question.estimated_minutes
        else 5
      end
    );
  end if;

  return v_saved;
end;
$$;

revoke all on function public.save_question_progress(uuid, text, integer, boolean, integer, boolean, text, boolean, text, boolean) from public, anon;
grant execute on function public.save_question_progress(uuid, text, integer, boolean, integer, boolean, text, boolean, text, boolean) to authenticated;

-- ---------------------------------------------------------------------------
-- 2. Expanded Curriculum: 32 Java Concept Lessons & 171 Questions
-- ---------------------------------------------------------------------------

update public.concepts set order_index = order_index + 10000 where order_index < 10000;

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
  $dsa${"title":"Checking if an array contains any duplicate","input":"nums = [4, 7, 2, 7]","trace":["Start with seen = new HashSet<>() (empty set).","Read 4 -> not in seen -> seen = {4}.","Read 7 -> not in seen -> seen = {4, 7}.","Read 2 -> not in seen -> seen = {4, 7, 2}.","Read 7 -> seen.add(7) returns false -> return true immediately!"],"output":"true (in 4 steps -> O(n) time, O(n) space)"}$dsa$::jsonb,
  $dsa$["Always check input size n in the problem constraints before picking an approach.","n <= 10³ allows O(n²); n <= 10⁵ usually needs O(n log n) or O(n); n <= 20 hints at O(2ⁿ) backtracking."]$dsa$::jsonb,
  'big_o',
  $dsa$[{"title":"Count dominant loops relative to n","detail":"One loop over n items is O(n). A loop nested inside another over n items is O(n²)."},{"title":"Drop constants and smaller terms","detail":"Two separate O(n) passes (2n) simplify to O(n); O(n² + n) simplifies to O(n²)."},{"title":"Count extra memory allocations","detail":"New arrays, HashSet/HashMap collections, and recursive call stack depth count toward space complexity."}]$dsa$::jsonb,
  $dsa$["O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ).","Always inspect constraints first to pick a passing complexity."]$dsa$::jsonb,
  $dsa$["Calling `list.contains(x)` or `Arrays.copyOfRange(nums, i, j)` inside a loop without noticing it adds an extra O(n) factor.","Forgetting that recursion uses O(depth) stack memory."]$dsa$::jsonb,
  $dsa${"java":"import java.util.HashSet;\nimport java.util.Set;\n\nclass Solution {\n    public boolean hasDuplicate(int[] nums) {\n        Set<Integer> seen = new HashSet<>();\n        for (int num : nums) {     // Runs at most n times -> O(n)\n            if (!seen.add(num)) {  // HashSet add/lookup is O(1) avg\n                return true;\n            }\n        }\n        return false;\n    }\n}"}$dsa$::jsonb,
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
  'Each recursive call pauses the current method on a stack of sticky notes, solves a smaller subproblem, and resumes when the note below returns.',
  'Recursion is a method calling itself on a strictly smaller input until it hits a base case that returns directly without further calls.',
  'Trees, backtracking, divide-and-conquer sorting, and graph traversals are naturally nested—recursion expresses them in a few clean lines instead of manual stacks.',
  $dsa${"title":"Tracing factorial(3) on the call stack","input":"n = 3","trace":["factorial(3) waits for 3 * factorial(2)","factorial(2) waits for 2 * factorial(1)","factorial(1) hits base case -> returns 1","factorial(2) resumes -> returns 2 * 1 = 2","factorial(3) resumes -> returns 3 * 2 = 6"],"output":"6"}$dsa$::jsonb,
  $dsa$["The problem can be broken into smaller self-similar subproblems (trees, subsets, Fibonacci).","Problem constraints mention nested structures or recursive definitions."]$dsa$::jsonb,
  'recursion_stack',
  $dsa$[{"title":"Define the base case first","detail":"Decide the simplest input (such as n <= 1 or node == null) that returns an answer directly."},{"title":"Make progress toward the base case","detail":"Each call must pass a smaller argument (n - 1, node.left, left + 1) so it eventually terminates."},{"title":"Combine the returned results","detail":"Use the subproblem return values to build the current call's answer."}]$dsa$::jsonb,
  $dsa$["Every active recursive call occupies a frame on the JVM call stack (O(depth) space).","Branching recursion without caching repeats work exponentially (O(2ⁿ))."]$dsa$::jsonb,
  $dsa$["Forgetting the base case, causing a StackOverflowError.","Recomputing identical recursive states (e.g., naive fib(n - 1) + fib(n - 2)) instead of memoizing with a HashMap or array."]$dsa$::jsonb,
  $dsa${"java":"import java.util.HashMap;\nimport java.util.Map;\n\nclass Solution {\n    public int fib(int n) {\n        return fibMemo(n, new HashMap<>());\n    }\n\n    private int fibMemo(int n, Map<Integer, Integer> memo) {\n        if (n <= 1) {                    // Base case\n            return n;\n        }\n        if (memo.containsKey(n)) {       // Reuse cached subproblem\n            return memo.get(n);\n        }\n        int ans = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);\n        memo.put(n, ans);\n        return ans;\n    }\n}"}$dsa$::jsonb,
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
  $dsa$[{"title":"Keep a running total during traversal","detail":"Initialize total = 0 and add nums[i] once per step into an int[] of length nums.length."},{"title":"Query any slice [l..r] in O(1)","detail":"With prefix[0] = 0 and prefix[i + 1] = prefix[i] + nums[i], sum(l..r) = prefix[r + 1] - prefix[l]."}]$dsa$::jsonb,
  $dsa$["Index access and ArrayList end-add are O(1) amortized; inserting at index 0 is O(n).","Prefix sums trade O(n) setup for O(1) range sums."]$dsa$::jsonb,
  $dsa$["Calling `list.remove(0)` or `list.add(0, x)` on an ArrayList inside a loop, shifting all elements in O(n) every step.","Off-by-one bugs when subtracting prefix[l - 1] at l == 0."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int[] runningSum(int[] nums) {\n        int[] ans = new int[nums.length];\n        int total = 0;\n        for (int i = 0; i < nums.length; i++) {\n            total += nums[i];\n            ans[i] = total;\n        }\n        return ans;\n    }\n}"}$dsa$::jsonb,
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
  $dsa$["Input array is sorted (or Arrays.sort is allowed) and you need pairs/triplets matching a target.","Checking palindromes, merging two sorted arrays, or maximizing container area between two boundaries."]$dsa$::jsonb,
  'two_pointers',
  $dsa$[{"title":"Place pointers at starting boundaries","detail":"Set int left = 0, right = numbers.length - 1; for converging scans."},{"title":"Decide which pointer moves","detail":"Compare the pair against the goal and move the pointer that strictly eliminates impossible candidates."},{"title":"Skip duplicates if unique combinations are required","detail":"After finding a valid 3Sum triplet, advance past equal consecutive values."}]$dsa$::jsonb,
  $dsa$["Runs in O(n) time and O(1) extra space on sorted/symmetric inputs.","Always prove why moving one pointer cannot skip a valid answer."]$dsa$::jsonb,
  $dsa$["Using while (left <= right) when two distinct indices are required (use left < right).","Forgetting to skip consecutive duplicates in 3Sum."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int[] twoSumSorted(int[] numbers, int target) {\n        int left = 0;\n        int right = numbers.length - 1;\n        while (left < right) {\n            int curr = numbers[left] + numbers[right];\n            if (curr == target) {\n                return new int[] { left + 1, right + 1 };\n            }\n            if (curr < target) {\n                left++;\n            } else {\n                right--;\n            }\n        }\n        return new int[0];\n    }\n}"}$dsa$::jsonb,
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
  $dsa${"title":"Longest substring without repeating characters","input":"s = \"abca\"","trace":["right=0 ('a'): window={'a'}, best=1","right=1 ('b'): window={'a','b'}, best=2","right=2 ('c'): window={'a','b','c'}, best=3","right=3 ('a'): duplicate! remove s.charAt(0)='a', left=1 -> add 'a' -> len=3"],"output":"3"}$dsa$::jsonb,
  $dsa$["The problem asks for the longest, shortest, or count of contiguous subarrays or substrings.","Adding elements grows a monotonic quantity (or breaks uniqueness/k-replacements) and shrinking left restores it."]$dsa$::jsonb,
  'sliding_window',
  $dsa$[{"title":"Expand right boundary","detail":"Add nums[right] or s.charAt(right) into your window state (HashSet, sum, or frequency HashMap)."},{"title":"Shrink left while invalid","detail":"While the window constraint is violated, remove s.charAt(left) from state and increment left."},{"title":"Update best answer","detail":"Compute current window length with right - left + 1."}]$dsa$::jsonb,
  $dsa$["Window length is always right - left + 1.","Only works on contiguous subarrays/substrings."]$dsa$::jsonb,
  $dsa$["Forgetting to remove s.charAt(left) from the window HashMap/HashSet before incrementing left.","Applying positive-only sum sliding window when negative numbers exist."]$dsa$::jsonb,
  $dsa${"java":"import java.util.HashSet;\nimport java.util.Set;\n\nclass Solution {\n    public int lengthOfLongestSubstring(String s) {\n        Set<Character> window = new HashSet<>();\n        int left = 0;\n        int best = 0;\n        for (int right = 0; right < s.length(); right++) {\n            char ch = s.charAt(right);\n            while (window.contains(ch)) {\n                window.remove(s.charAt(left));\n                left++;\n            }\n            window.add(ch);\n            best = Math.max(best, right - left + 1);\n        }\n        return best;\n    }\n}"}$dsa$::jsonb,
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
  'Compare anagrams by character counts, check palindromes in O(1) space, and build strings with StringBuilder.',
  'Two words are anagrams if dumping their letter tiles onto a table leaves identical piles for ''a'' through ''z''.',
  'Strings in Java are immutable objects. Counting frequencies with an `int[26]` array (or `HashMap<Character, Integer>`) and scanning inward with two pointers solves anagram, palindrome, and substring matching problems cleanly.',
  'Frequency counting drops anagram checks from O(n log n) sorting to O(n) time and O(1) fixed-alphabet space.',
  $dsa${"title":"Checking if 'rat' and 'tar' are anagrams","input":"s = \"rat\", t = \"tar\"","trace":["Length check: 3 == 3 -> continue.","Process pairs: (+r, -t), (+a, -a), (+t, -r).","All counts cancel out to 0 -> true!"],"output":"true"}$dsa$::jsonb,
  $dsa$["Problems mention anagrams, character permutations, palindromes, or letter frequencies.","Alphabet is restricted (e.g., lowercase English letters a–z)."]$dsa$::jsonb,
  'strings_freq',
  $dsa$[{"title":"Verify matching lengths early","detail":"Two strings of different lengths can never be anagrams."},{"title":"Count frequencies in an int[26] array or HashMap","detail":"Increment for s.charAt(i) - 'a', decrement for t.charAt(i) - 'a', or serialize counts with StringBuilder as a HashMap key to group anagrams."}]$dsa$::jsonb,
  $dsa$["Strings are immutable in Java—build results with `StringBuilder` and call `toString()` once.","Compare string contents with `.equals()`, never `==`."]$dsa$::jsonb,
  $dsa$["Repeatedly concatenating `res += ch` inside a loop (O(n²) copying instead of O(n) `StringBuilder.append`).","Using `==` to compare two `String` objects instead of `.equals()`."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public boolean isAnagram(String s, String t) {\n        if (s.length() != t.length()) {\n            return false;\n        }\n        int[] counts = new int[26];\n        for (int i = 0; i < s.length(); i++) {\n            counts[s.charAt(i) - 'a']++;\n            counts[t.charAt(i) - 'a']--;\n        }\n        for (int count : counts) {\n            if (count != 0) {\n                return false;\n            }\n        }\n        return true;\n    }\n}"}$dsa$::jsonb,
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
  'Instead of searching every seat in a theater for someone who matches your ticket, ask the check-in desk directly if seat (target - yourValue) already arrived.',
  'A `HashSet` stores unique items for instant membership testing, while a `HashMap` stores key -> value pairs (indices, counts, or grouped lists) in average O(1) time.',
  'Eliminates inner linear scans—turning O(n²) pair lookups and frequency counts into fast O(n) single passes.',
  $dsa${"title":"Two Sum complement lookup","input":"nums = [2, 7, 11], target = 9","trace":["i=0 (2): need 9 - 2 = 7. Not in seen -> seen = {2: 0}.","i=1 (7): need 9 - 7 = 2. Found in seen at index 0! Return [0, 1]."],"output":"[0, 1]"}$dsa$::jsonb,
  $dsa$["Problem asks for duplicates, two numbers summing to target, frequency counts, or O(n) grouping.","Array is unsorted and you can afford O(n) extra memory."]$dsa$::jsonb,
  'hash_map',
  $dsa$[{"title":"Choose HashSet vs HashMap","detail":"Use `HashSet<T>` when you only need presence; use `HashMap<K, V>` when you need indices or counts (with `getOrDefault` / `computeIfAbsent`)."},{"title":"Check complement before inserting","detail":"In Two Sum, look up `target - nums[i]` before calling `seen.put(nums[i], i)` so an element never pairs with itself."}]$dsa$::jsonb,
  $dsa$["Average O(1) lookup, insertion, and deletion with `HashMap` and `HashSet`.","Use `String`, boxed primitives, or `List<Integer>` as map keys—never raw arrays like `int[]`."]$dsa$::jsonb,
  $dsa$["Inserting `nums[i]` into the map before checking `target - nums[i]`.","Using an `int[]` directly as a `HashMap` key (Java arrays compare object identity, not contents!)."]$dsa$::jsonb,
  $dsa${"java":"import java.util.HashMap;\nimport java.util.Map;\n\nclass Solution {\n    public int[] twoSum(int[] nums, int target) {\n        Map<Integer, Integer> seen = new HashMap<>();\n        for (int i = 0; i < nums.length; i++) {\n            int needed = target - nums[i];\n            if (seen.containsKey(needed)) {\n                return new int[] { seen.get(needed), i };\n            }\n            seen.put(nums[i], i);\n        }\n        return new int[0];\n    }\n}"}$dsa$::jsonb,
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
  'Merge Sort & Sorting Foundations',
  'Hashing & Sorting',
  'Understand stable divide-and-conquer sorting with guaranteed O(n log n) performance.',
  'Merge Sort splits a messy deck down to 1-card piles and zips already-sorted halves together without ever losing order of equal cards.',
  'Sorting arranges elements in order so duplicates sit next to each other, two pointers apply, and binary search works. Merge Sort recursively splits the array in half and merges sorted subarrays in guaranteed O(n log n) time using O(n) merge memory. Java''s `Arrays.sort` uses TimSort (stable, Merge-based) for objects and Dual-Pivot Quicksort for primitives.',
  'Reliable worst-case O(n log n) runtime handles adversarial sorted inputs, and the merge step itself unlocks counting inversions and merging sorted lists.',
  $dsa${"title":"Merge Sort trace on [5, 2, 3, 1]","input":"[5, 2, 3, 1]","trace":["Split into [5, 2] and [3, 1]","Split into [5], [2] -> merge -> [2, 5]","Split into [3], [1] -> merge -> [1, 3]","Merge [2, 5] and [1, 3] with two pointers -> [1, 2, 3, 5]"],"output":"[1, 2, 3, 5]"}$dsa$::jsonb,
  $dsa$["Worst-case O(n log n) is required and O(n) auxiliary space is allowed.","Stability matters (equal keys must preserve their original relative order) or you are merging sorted streams/lists."]$dsa$::jsonb,
  'sorting_merge',
  $dsa$[{"title":"Divide array in half recursively","detail":"Base case: array of length <= 1 is already sorted."},{"title":"Merge two sorted halves","detail":"Compare left[i] <= right[j] (using <= preserves stability) and copy the smaller value first."}]$dsa$::jsonb,
  $dsa$["Merge Sort is stable and guaranteed O(n log n) worst-case.","Use `Integer.compare(a, b)` inside Java comparators instead of `a - b` to prevent overflow."]$dsa$::jsonb,
  $dsa$["Writing `<` instead of `<=` during merge breaks stability.","Writing `(a, b) -> a[0] - b[0]` in `Arrays.sort` when negative values can cause integer overflow."]$dsa$::jsonb,
  $dsa${"java":"import java.util.Arrays;\n\nclass Solution {\n    public int[] mergeSort(int[] nums) {\n        if (nums.length <= 1) {\n            return nums;\n        }\n        int mid = nums.length / 2;\n        int[] left = mergeSort(Arrays.copyOfRange(nums, 0, mid));\n        int[] right = mergeSort(Arrays.copyOfRange(nums, mid, nums.length));\n        return merge(left, right);\n    }\n\n    private int[] merge(int[] left, int[] right) {\n        int[] merged = new int[left.length + right.length];\n        int i = 0, j = 0, k = 0;\n        while (i < left.length && j < right.length) {\n            if (left[i] <= right[j]) {\n                merged[k++] = left[i++];\n            } else {\n                merged[k++] = right[j++];\n            }\n        }\n        while (i < left.length) merged[k++] = left[i++];\n        while (j < right.length) merged[k++] = right[j++];\n        return merged;\n    }\n}"}$dsa$::jsonb,
  'O(n log n) always',
  'O(n)',
  8,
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
  'quicksort-and-basic-sorts',
  'Basic Sorts & Quicksort Partitioning',
  'Hashing & Sorting',
  'Compare O(n²) elementary sorts (Bubble, Selection, Insertion) with in-place Quicksort partitioning.',
  'Insertion Sort slides each new playing card left into place; Quicksort picks a pivot card, puts smaller cards left and bigger right, and sorts each side in place.',
  'Basic O(n²) sorts teach core invariants: Bubble swaps adjacent inversions, Selection picks the minimum per pass, and Insertion shifts elements right (running in O(n) on nearly sorted data!). Quicksort partitions around a pivot in O(n) so the pivot lands at its final index, averaging O(n log n) time in O(log n) stack space.',
  'Partitioning is the engine behind Dutch National Flag 3-way sorting (Sort Colors), Quickselect (O(n) average Kth largest), and custom comparator problems.',
  $dsa${"title":"Lomuto partition on [4, 7, 2, 5, 3] with pivot = 3","input":"nums = [4, 7, 2, 5, 3], pivot = nums[4] = 3","trace":["store = 0; j=0 (4 > 3) skip; j=1 (7 > 3) skip","j=2 (2 <= 3): swap nums[2] and nums[0] -> [2, 7, 4, 5, 3], store = 1","j=3 (5 > 3) skip","Final pivot swap nums[1] and nums[4] -> [2, 3, 4, 5, 7], pivot index = 1"],"output":"pivot index 1 ([2] | 3 | [4, 5, 7])"}$dsa$::jsonb,
  $dsa$["In-place sorting with O(log n) extra stack space (Quicksort) or very small / nearly sorted arrays (Insertion Sort).","Value-bucket counting or 3-way partitioning (0s, 1s, 2s) when only a few distinct values exist."]$dsa$::jsonb,
  'sorting_merge',
  $dsa$[{"title":"Choose a balanced pivot before partitioning","detail":"Swap a middle or random index to `high` so already-sorted inputs don't degrade Quicksort to O(n²)."},{"title":"Sweep store boundary across [low..high - 1]","detail":"Whenever `nums[j] <= pivot`, swap with `nums[store]` and increment `store`; finish by swapping pivot into `store`."},{"title":"Recurse on both sides excluding pivot","detail":"Sort `[low, p - 1]` and `[p + 1, high]` independently."}]$dsa$::jsonb,
  $dsa$["Insertion Sort is stable and O(n) best-case on nearly sorted arrays; Bubble and Selection are mainly educational.","Quicksort averages O(n log n) in-place, but worst-case is O(n²) without a good/random pivot."]$dsa$::jsonb,
  $dsa$["Picking `nums[high]` unconditionally without randomizing or using the midpoint, causing TLE on sorted arrays.","Recursing on `[low, p]` instead of `[low, p - 1]` in Lomuto partition, causing infinite recursion."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public void insertionSort(int[] nums) {\n        for (int i = 1; i < nums.length; i++) {\n            int key = nums[i];\n            int j = i - 1;\n            while (j >= 0 && nums[j] > key) {\n                nums[j + 1] = nums[j];\n                j--;\n            }\n            nums[j + 1] = key;\n        }\n    }\n\n    public void quickSort(int[] nums, int low, int high) {\n        if (low >= high) {\n            return;\n        }\n        int mid = low + (high - low) / 2;\n        swap(nums, mid, high); // Move midpoint pivot to end to avoid sorted O(n^2)\n        int pivotIdx = partition(nums, low, high);\n        quickSort(nums, low, pivotIdx - 1);\n        quickSort(nums, pivotIdx + 1, high);\n    }\n\n    private int partition(int[] nums, int low, int high) {\n        int pivot = nums[high];\n        int store = low;\n        for (int j = low; j < high; j++) {\n            if (nums[j] <= pivot) {\n                swap(nums, store, j);\n                store++;\n            }\n        }\n        swap(nums, store, high);\n        return store;\n    }\n\n    private void swap(int[] nums, int i, int j) {\n        int tmp = nums[i];\n        nums[i] = nums[j];\n        nums[j] = tmp;\n    }\n}"}$dsa$::jsonb,
  'O(n²) basic / O(n log n) avg Quick',
  'O(1) basic / O(log n) Quick stack',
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  'binary-search-pattern',
  'Binary Search & Rotated Arrays',
  'Search & Linked Lists',
  'Cut sorted and rotated-sorted arrays in half repeatedly to find targets in O(log n).',
  'Opening a dictionary straight to the middle lets you throw away half the pages in a single glance.',
  'Binary Search narrows an inclusive interval [left, right] by comparing the midpoint against a target. On a rotated sorted array, at least one half ([left..mid] or [mid..right]) is still strictly sorted—identify it first, then check whether target lies inside that sorted range.',
  'Searches 1,000,000 sorted elements in ~20 comparisons and extends cleanly to flattened sorted 2D matrices.',
  $dsa${"title":"Finding target = 7 in a sorted array","input":"nums = [1, 3, 5, 7, 9], target = 7","trace":["left=0, right=4 -> mid=2 (nums[2]=5 < 7) -> left = 3","left=3, right=4 -> mid=3 (nums[3]=7 == 7) -> return 3"],"output":"Index 3"}$dsa$::jsonb,
  $dsa$["Input array or matrix is sorted (or rotated-sorted) and O(log n) time is required.","Looking up an exact target value or pivot minimum."]$dsa$::jsonb,
  'binary_search',
  $dsa$[{"title":"Maintain strict inclusive bounds [left, right]","detail":"Loop while (left <= right) and compute int mid = left + (right - left) / 2; to avoid 32-bit int overflow."},{"title":"Discard the half that cannot contain target","detail":"Set left = mid + 1 or right = mid - 1 so the search range always shrinks strictly."}]$dsa$::jsonb,
  $dsa$["Always compute `mid = left + (right - left) / 2` in Java—`(left + right) / 2` can overflow `int`.","In rotated sorted arrays, one side of `mid` is always sorted."]$dsa$::jsonb,
  $dsa$["Writing `left = mid` or `right = mid` under `while (left <= right)`, causing an infinite loop.","Using `<` instead of `<=` when comparing `nums[left] <= nums[mid]` in rotated arrays."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int binarySearch(int[] nums, int target) {\n        int left = 0;\n        int right = nums.length - 1;\n        while (left <= right) {\n            int mid = left + (right - left) / 2;\n            if (nums[mid] == target) {\n                return mid;\n            }\n            if (nums[mid] < target) {\n                left = mid + 1;\n            } else {\n                right = mid - 1;\n            }\n        }\n        return -1;\n    }\n}"}$dsa$::jsonb,
  'O(log n)',
  'O(1)',
  10,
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
  (select id from public.roadmap_stages where slug = 'binary-search'),
  'binary-search-on-answers',
  'Binary Search Boundaries & Search on Answers',
  'Search & Linked Lists',
  'Find first/last duplicate boundaries and minimize valid speeds or capacities over monotonic predicates.',
  'If you can eat all bananas at speed 6, you can also eat them at 7, 8, 9... Turn the question into a yes/no wall (false, false, true, true) and binary search the first ''true''.',
  'Boundary search replaces exact equality with `lowerBound`—finding the smallest index where a condition holds (duplicates, insertion position, first bad version). Binary Search on Answers applies the same template to a numeric answer range `[low, high]` using a linear `canFinish(mid)` helper.',
  'Turns optimization problems (''minimum possible speed, days, or max load'') into simple feasibility checks in O(n log R) time.',
  $dsa${"title":"Koko Eating Bananas: piles = [3, 6, 7, 11], h = 8 hours","input":"piles = [3, 6, 7, 11], h = 8 (search speed k in [1..11])","trace":["mid = 6: hours = ceil(3/6)+ceil(6/6)+ceil(7/6)+ceil(11/6) = 1+1+2+2 = 6 <= 8 -> feasible! right = 6","mid = 3: hours = 1+2+3+4 = 10 > 8 -> too slow! left = 4","mid = 5: hours = 1+2+2+3 = 8 <= 8 -> feasible! right = 5","mid = 4: hours = 1+2+2+3 = 8 <= 8 -> feasible! right = 4 (left == right)"],"output":"Minimum speed k = 4"}$dsa$::jsonb,
  $dsa$["Duplicates exist and you need the leftmost (first >= target) or rightmost occurrence.","Problem asks for 'minimum speed/capacity/days' or 'minimize the maximum' with a monotonic feasibility rule."]$dsa$::jsonb,
  'binary_search',
  $dsa$[{"title":"Use half-open convergence while (left < right)","detail":"When `feasible(mid)` is true, keep `mid` via `right = mid`; when false, discard via `left = mid + 1`."},{"title":"Pick safe inclusive answer bounds","detail":"For speed/capacity, `left = 1` (never 0 when dividing!) and `right = maxPile`. Accumulate totals in a `long`."}]$dsa$::jsonb,
  $dsa$["`while (left < right)` with `right = mid` and `left = mid + 1` cleanly converges on the first true index.","Ceiling division for positive integers in Java is `(pile + speed - 1) / speed`."]$dsa$::jsonb,
  $dsa$["Setting `left = 0` when `mid` is used as a divisor (causes `ArithmeticException: / by zero`).","Summing hours or weights into `int` instead of `long`, risking overflow on large inputs."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int lowerBound(int[] nums, int target) {\n        int left = 0;\n        int right = nums.length;\n        while (left < right) {\n            int mid = left + (right - left) / 2;\n            if (nums[mid] >= target) {\n                right = mid;\n            } else {\n                left = mid + 1;\n            }\n        }\n        return left;\n    }\n\n    public int minEatingSpeed(int[] piles, int h) {\n        int left = 1;\n        int right = 1;\n        for (int pile : piles) {\n            right = Math.max(right, pile);\n        }\n        while (left < right) {\n            int mid = left + (right - left) / 2;\n            if (canFinish(piles, h, mid)) {\n                right = mid;\n            } else {\n                left = mid + 1;\n            }\n        }\n        return left;\n    }\n\n    private boolean canFinish(int[] piles, int h, int speed) {\n        long hours = 0;\n        for (int pile : piles) {\n            hours += (pile + speed - 1L) / speed;\n        }\n        return hours <= h;\n    }\n}"}$dsa$::jsonb,
  'O(log n) bound / O(n log R) answer',
  'O(1)',
  11,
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
  'Singly Linked Lists & Reversal',
  'Search & Linked Lists',
  'Traverse node chains safely and reverse pointers in-place with O(1) extra memory.',
  'Think of a scavenger hunt where each clue holds the next address—save the old address before changing where the clue points.',
  'A singly linked list connects `ListNode` objects via `.next` references rather than contiguous memory. Reversing a list iteratively keeps three references (`prev`, `curr`, `nxt`) to flip each arrow backward in a single O(n) pass.',
  'In-place reversal is the foundational mutation primitive used by Palindrome Linked List, Reorder List, and Reverse Nodes in k-Group.',
  $dsa${"title":"Reversing 1 -> 2 -> 3 -> null","input":"head = 1 -> 2 -> 3 -> null","trace":["prev=null, curr=1: save nxt=2, set 1.next=null, prev=1, curr=2","prev=1, curr=2: save nxt=3, set 2.next=1, prev=2, curr=3","prev=2, curr=3: save nxt=null, set 3.next=2, prev=3, curr=null"],"output":"3 -> 2 -> 1 -> null"}$dsa$::jsonb,
  $dsa$["Input is a ListNode chain requiring reversal, duplicate skipping, or Nth-from-end rewiring.","Constraints ask for O(1) extra space on linked structures."]$dsa$::jsonb,
  'linked_list',
  $dsa$[{"title":"Save nxt = curr.next before rewiring","detail":"Never overwrite curr.next until nxt holds the remaining list."},{"title":"Advance prev then curr","detail":"After `curr.next = prev;`, slide `prev = curr;` and `curr = nxt;` until `curr == null`."}]$dsa$::jsonb,
  $dsa$["At loop exit (`curr == null`), `prev` points to the new head.","Iterative reversal uses O(1) space; recursive reversal uses O(n) stack space."]$dsa$::jsonb,
  $dsa$["Losing the tail of the list by forgetting `ListNode nxt = curr.next;`.","Returning `head` (now the tail!) instead of `prev`."]$dsa$::jsonb,
  $dsa${"java":"class ListNode {\n    int val;\n    ListNode next;\n    ListNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    public ListNode reverseList(ListNode head) {\n        ListNode prev = null;\n        ListNode curr = head;\n        while (curr != null) {\n            ListNode nxt = curr.next;\n            curr.next = prev;\n            prev = curr;\n            curr = nxt;\n        }\n        return prev;\n    }\n}"}$dsa$::jsonb,
  'O(n)',
  'O(1)',
  12,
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
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  'linked-list-merging-and-cycles',
  'Fast/Slow Pointers & Merging Lists',
  'Search & Linked Lists',
  'Find midpoints, detect cycles with Floyd''s Tortoise & Hare, and merge sorted lists with dummy sentinels.',
  'Two runners on a circular track where one moves twice as fast must eventually lap the other; a dummy starting node lets you stitch two sorted queues without checking which goes first.',
  'Fast/Slow pointers advance `slow` by 1 node and `fast` by 2 nodes per iteration. When `fast` hits `null`, `slow` stands at the midpoint; if `slow == fast`, there is a cycle (resetting one pointer to `head` and stepping both by 1 meets at the cycle entry). A dummy sentinel node `new ListNode(0)` removes empty-head branches while merging sorted chains.',
  'Solves midpoint splitting, palindrome verification, cycle detection, and K-way merging in O(1) extra space.',
  $dsa${"title":"Merging 1 -> 4 and 2 -> 3 using a dummy head","input":"l1 = 1 -> 4, l2 = 2 -> 3","trace":["dummy(0), tail = dummy. Compare 1 vs 2 -> attach 1, l1=4, tail=1","Compare 4 vs 2 -> attach 2, l2=3, tail=2","Compare 4 vs 3 -> attach 3, l2=null, tail=3","l2 exhausted -> attach remaining l1 (4) -> return dummy.next"],"output":"1 -> 2 -> 3 -> 4"}$dsa$::jsonb,
  $dsa$["Finding the middle of a list, checking/locating a cycle, or splitting a list to reorder/palindrome-check.","Stitching two sorted linked lists together without allocating new nodes."]$dsa$::jsonb,
  'linked_list',
  $dsa$[{"title":"Guard both fast and fast.next","detail":"Always loop `while (fast != null && fast.next != null)` so `fast.next.next` never throws NullPointerException."},{"title":"Use dummy sentinel and attach leftover tail","detail":"Return `dummy.next` after linking `tail.next = (l1 != null) ? l1 : l2;`."}]$dsa$::jsonb,
  $dsa$["Floyd's algorithm detects cycles in O(n) time and O(1) memory (no HashSet needed).","Dummy sentinels remove special-case code for the very first inserted node."]$dsa$::jsonb,
  $dsa$["Checking `slow.val == fast.val` instead of reference equality `slow == fast` when detecting cycles.","Forgetting to sever `prev.next = null` before reversing the second half of a split list."]$dsa$::jsonb,
  $dsa${"java":"class ListNode {\n    int val;\n    ListNode next;\n    ListNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    public boolean hasCycle(ListNode head) {\n        ListNode slow = head;\n        ListNode fast = head;\n        while (fast != null && fast.next != null) {\n            slow = slow.next;\n            fast = fast.next.next;\n            if (slow == fast) {\n                return true;\n            }\n        }\n        return false;\n    }\n\n    public ListNode mergeTwoLists(ListNode l1, ListNode l2) {\n        ListNode dummy = new ListNode(0);\n        ListNode tail = dummy;\n        while (l1 != null && l2 != null) {\n            if (l1.val <= l2.val) {\n                tail.next = l1;\n                l1 = l1.next;\n            } else {\n                tail.next = l2;\n                l2 = l2.next;\n            }\n            tail = tail.next;\n        }\n        tail.next = (l1 != null) ? l1 : l2;\n        return dummy.next;\n    }\n}"}$dsa$::jsonb,
  'O(n) / O(n + m)',
  'O(1)',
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
  (select id from public.roadmap_stages where slug = 'stacks'),
  'stacks-and-monotonic-stack',
  'Stacks, Parentheses & Monotonic Stacks',
  'Stacks & Queues',
  'Process nested brackets in LIFO order and resolve next-greater queries in O(n) with ArrayDeque.',
  'A stack of plates pops the newest plate first; a monotonic stack pops smaller plates underneath whenever a bigger plate arrives.',
  'A Stack follows Last-In, First-Out (LIFO). In Java, prefer `Deque<Integer> stack = new ArrayDeque<>()` over the legacy synchronized `Stack` class. Beyond matching parentheses, a Monotonic Stack keeps waiting indices in sorted order—resolving next-greater queries in O(n) total time.',
  'Replaces O(n²) ''look ahead for the next warmer/larger bar'' scans with a single linear pass.',
  $dsa${"title":"Daily Temperatures on [73, 74, 71, 75]","input":"temps = [73, 74, 71, 75]","trace":["i=0 (73): push 0 -> stack=[0]","i=1 (74): 74 > 73 -> pop 0, ans[0]=1-0=1 -> push 1 -> stack=[1]","i=2 (71): 71 <= 74 -> push 2 -> stack=[1, 2]","i=3 (75): pops 2 (ans[2]=1), pops 1 (ans[1]=2) -> push 3"],"output":"[1, 2, 1, 0]"}$dsa$::jsonb,
  $dsa$["Matching nested brackets, parsing expressions, or tracking undo history.","Finding the 'next greater', 'next warmer', or 'previous smaller' element."]$dsa$::jsonb,
  'stack_lifo',
  $dsa$[{"title":"Store indices rather than values in Monotonic Stack","detail":"Indices let you look up temps[idx] AND compute index distance i - idx."},{"title":"Pop while current breaks monotonic order","detail":"Each index enters and leaves the stack at most once -> O(n) total."}]$dsa$::jsonb,
  $dsa$["Use `ArrayDeque` for fast, unsynchronized O(1) `push`/`pop`/`peek`.","In Valid Parentheses, always finish with `return stack.isEmpty();`."]$dsa$::jsonb,
  $dsa$["Calling `stack.peek()` or `stack.pop()` without checking `!stack.isEmpty()` first (throws `NoSuchElementException`).","Using legacy `java.util.Stack` when `ArrayDeque` is faster and recommended."]$dsa$::jsonb,
  $dsa${"java":"import java.util.ArrayDeque;\nimport java.util.Deque;\n\nclass Solution {\n    public int[] dailyTemperatures(int[] temps) {\n        int[] ans = new int[temps.length];\n        Deque<Integer> stack = new ArrayDeque<>(); // Indices waiting for warmer day\n        for (int i = 0; i < temps.length; i++) {\n            while (!stack.isEmpty() && temps[i] > temps[stack.peek()]) {\n                int prev = stack.pop();\n                ans[prev] = i - prev;\n            }\n            stack.push(i);\n        }\n        return ans;\n    }\n}"}$dsa$::jsonb,
  'O(n)',
  'O(n)',
  14,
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
  'Manage FIFO event windows and track sliding-window maximums in O(n) using Java ArrayDeque.',
  'Like a line at a ticket window—front leaves first. A Monotonic Deque also kicks out weaker older candidates from the back when a stronger newcomer enters.',
  'A Queue enforces First-In, First-Out (FIFO). Java''s `ArrayDeque` supports O(1) `offerLast`/`pollFirst`/`pollLast` at both ends. A Monotonic Decreasing Deque keeps sliding-window candidate indices sorted so `dq.peekFirst()` is always the current window''s maximum.',
  'Powers Breadth-First Search, sliding rate limiters, and solves Sliding Window Maximum in O(n) instead of O(n · k).',
  $dsa${"title":"Sliding Window Maximum (k = 3) on [1, 3, -1, -3, 5]","input":"nums = [1, 3, -1, -3, 5], k = 3","trace":["i=0 (1): dq=[0]","i=1 (3): 3>=1 poll 0, dq=[1]","i=2 (-1): dq=[1, 2] -> window [1,3,-1] max=nums[1]=3","i=3 (-3): dq=[1, 2, 3] -> window [3,-1,-3] max=nums[1]=3","i=4 (5): pollFirst expired 1, pollLast 3,2 (<5), dq=[4] -> max=nums[4]=5"],"output":"[3, 3, 5]"}$dsa$::jsonb,
  $dsa$["Level-by-level traversal (BFS) or expiring time-window streams (last 3000ms).","Need the maximum or minimum of every fixed-size sliding window in O(n)."]$dsa$::jsonb,
  'queue_deque',
  $dsa$[{"title":"Expire out-of-window index from the front","detail":"If `!dq.isEmpty() && dq.peekFirst() <= i - k`, call `dq.pollFirst()`."},{"title":"Maintain descending order from the back","detail":"Call `dq.pollLast()` while `nums[dq.peekLast()] <= nums[i]`, then `dq.offerLast(i)`."}]$dsa$::jsonb,
  $dsa$["Use `ArrayDeque` for O(1) `pollFirst()`—never `ArrayList.remove(0)`.","Store indices in monotonic deques so window expiration is exact."]$dsa$::jsonb,
  $dsa$["Calling `ArrayList.remove(0)` (O(n) shift per step) instead of `ArrayDeque.pollFirst()`.","Recording outputs before `i >= k - 1` when the first window isn't full yet."]$dsa$::jsonb,
  $dsa${"java":"import java.util.ArrayDeque;\nimport java.util.Deque;\n\nclass Solution {\n    public int[] maxSlidingWindow(int[] nums, int k) {\n        Deque<Integer> dq = new ArrayDeque<>();\n        int[] res = new int[nums.length - k + 1];\n        for (int i = 0; i < nums.length; i++) {\n            if (!dq.isEmpty() && dq.peekFirst() <= i - k) {\n                dq.pollFirst();\n            }\n            while (!dq.isEmpty() && nums[dq.peekLast()] <= nums[i]) {\n                dq.pollLast();\n            }\n            dq.offerLast(i);\n            if (i >= k - 1) {\n                res[i - k + 1] = nums[dq.peekFirst()];\n            }\n        }\n        return res;\n    }\n}"}$dsa$::jsonb,
  'O(n)',
  'O(k)',
  15,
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
  'Backtracking: Subsets & Decision Trees',
  'Trees & Heaps',
  'Explore all valid subsets systematically using the Choose -> Explore -> Unchoose template.',
  'Walk a maze with chalk: step down a branch (Choose), explore it (Explore), and erase your step back to the junction (Unchoose) before trying the next door.',
  'Backtracking runs DFS over an implicit decision tree of partial solutions. For subsets, passing a `start` index and advancing to `i + 1` ensures each subset is generated once without duplicates.',
  'Provides one reusable 10-line template that unlocks subsets, grid Word Search, and N-Queens.',
  $dsa${"title":"Generating all subsets of [1, 2]","input":"nums = [1, 2]","trace":["dfs(start=0): save []","Choose 1 -> dfs(1): save [1]","Choose 2 -> dfs(2): save [1, 2] -> Unchoose 2","Back at start=0 -> Unchoose 1 -> Choose 2 -> dfs(2): save [2]"],"output":"[[], [1], [1, 2], [2]]"}$dsa$::jsonb,
  $dsa$["Problem asks for 'all possible subsets / power set' or constraint placement on grids.","Input constraint n is small (typically n <= 15 or n <= 20)."]$dsa$::jsonb,
  'backtracking_tree',
  $dsa$[{"title":"Draw the choice at each level","detail":"Loop `for (int i = start; i < nums.length; i++)` so earlier indices are never revisited."},{"title":"Copy path on capture and undo after recurse","detail":"Call `res.add(new ArrayList<>(path));`, then `path.remove(path.size() - 1);` after the recursive call returns."}]$dsa$::jsonb,
  $dsa$["Always capture `new ArrayList<>(path)`—never the mutable `path` reference.","Sort input first when skipping duplicate values at the same recursion depth (`i > start && nums[i] == nums[i - 1]`)."]$dsa$::jsonb,
  $dsa$["Doing `res.add(path)` instead of `res.add(new ArrayList<>(path))`, leaving empty lists at the end.","Forgetting to undo `path.remove(path.size() - 1)`."]$dsa$::jsonb,
  $dsa${"java":"import java.util.ArrayList;\nimport java.util.List;\n\nclass Solution {\n    public List<List<Integer>> subsets(int[] nums) {\n        List<List<Integer>> res = new ArrayList<>();\n        dfs(0, nums, new ArrayList<>(), res);\n        return res;\n    }\n\n    private void dfs(int start, int[] nums, List<Integer> path, List<List<Integer>> res) {\n        res.add(new ArrayList<>(path));\n        for (int i = start; i < nums.length; i++) {\n            path.add(nums[i]);                    // Choose\n            dfs(i + 1, nums, path, res);          // Explore\n            path.remove(path.size() - 1);         // Unchoose\n        }\n    }\n}"}$dsa$::jsonb,
  'O(n · 2ⁿ)',
  'O(n) stack',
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
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  'backtracking-permutations-and-combinations',
  'Backtracking: Permutations & Combinations',
  'Trees & Heaps',
  'Distinguish order-invariant combinations (start index) from order-sensitive permutations (used array).',
  'Picking a 2-person committee treats (Ada, Ben) and (Ben, Ada) as the same combination; awarding Gold & Silver medals treats them as two different permutations.',
  'Combinations ignore order—use a `start` index so choices only move forward (`i + 1` for unique items, `i` when reuse is allowed) and prune when remaining elements cannot fill `k`. Permutations care about order—loop `0..n-1` on every depth and guard chosen positions with `boolean[] used`.',
  'Prevents the #1 backtracking confusion in interviews: accidentally generating permutations when the problem asks for combinations (or missing orderings).',
  $dsa${"title":"combine(3, 2) vs permute([1, 2])","input":"n = 3, k = 2 and nums = [1, 2]","trace":["combine(3, 2) uses start=1: picks [1,2], [1,3], then start=2 picks [2,3] (3 results)","permute([1, 2]) uses used[]: picks 1 -> used[0]=true -> picks 2 -> [1,2]; unmarks -> picks 2 -> picks 1 -> [2,1]"],"output":"combine: [[1,2],[1,3],[2,3]] | permute: [[1,2],[2,1]]"}$dsa$::jsonb,
  $dsa$["Fixed-size k choices or target-sum sets where order does NOT matter -> `start` index (Combinations).","All distinct orderings/arrangements where `[1, 2]` != `[2, 1]` -> `boolean[] used` (Permutations)."]$dsa$::jsonb,
  'backtracking_tree',
  $dsa$[{"title":"Choose `start` vs `boolean[] used` immediately","detail":"Order-invariant -> pass `start`; order-sensitive -> pass `boolean[] used`."},{"title":"Prune unreachable combination branches","detail":"In `combine(n, k)`, loop `i <= n - (k - path.size()) + 1` to stop before dead-end tails."}]$dsa$::jsonb,
  $dsa$["Combinations: C(n, k) outputs, pass `i + 1` (no reuse) or `i` (reuse allowed).","Permutations: n! outputs, reset `used[i] = false` immediately after returning from recursion."]$dsa$::jsonb,
  $dsa$["Using `for (int i = 0; i < n; i++)` in Combinations and returning duplicate orderings like `[1,2]` and `[2,1]`.","Forgetting `used[i] = false;` during backtracking, causing subsequent branches to miss valid permutations."]$dsa$::jsonb,
  $dsa${"java":"import java.util.ArrayList;\nimport java.util.List;\n\nclass Solution {\n    public List<List<Integer>> combine(int n, int k) {\n        List<List<Integer>> res = new ArrayList<>();\n        backtrackCombine(1, n, k, new ArrayList<>(), res);\n        return res;\n    }\n\n    private void backtrackCombine(int start, int n, int k, List<Integer> path, List<List<Integer>> res) {\n        if (path.size() == k) {\n            res.add(new ArrayList<>(path));\n            return;\n        }\n        int limit = n - (k - path.size()) + 1;\n        for (int i = start; i <= limit; i++) {\n            path.add(i);\n            backtrackCombine(i + 1, n, k, path, res);\n            path.remove(path.size() - 1);\n        }\n    }\n\n    public List<List<Integer>> permute(int[] nums) {\n        List<List<Integer>> res = new ArrayList<>();\n        backtrackPermute(nums, new boolean[nums.length], new ArrayList<>(), res);\n        return res;\n    }\n\n    private void backtrackPermute(int[] nums, boolean[] used, List<Integer> path, List<List<Integer>> res) {\n        if (path.size() == nums.length) {\n            res.add(new ArrayList<>(path));\n            return;\n        }\n        for (int i = 0; i < nums.length; i++) {\n            if (used[i]) continue;\n            used[i] = true;\n            path.add(nums[i]);\n            backtrackPermute(nums, used, path, res);\n            path.remove(path.size() - 1);\n            used[i] = false;\n        }\n    }\n}"}$dsa$::jsonb,
  'O(k · C(n, k)) / O(n · n!)',
  'O(n) stack',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  'binary-trees-dfs-bfs',
  'Binary Trees: Traversals, Depth & Diameter',
  'Trees & Heaps',
  'Navigate trees recursively with DFS (Pre/In/Post-order) or level-by-level with Queue BFS.',
  'DFS dives down one lineage to the leaves before backtracking; BFS sweeps horizontally across each generation level by level.',
  'Each binary tree `TreeNode` has at most two children (`left` and `right`). Post-order DFS computes child heights bottom-up so parent nodes derive both max depth (`1 + Math.max(left, right)`) and diameter (`Math.max(best, left + right)`) in one O(n) pass. BFS uses an `ArrayDeque` and snapshots `q.size()` per level.',
  'Hierarchical data—DOM trees, file systems, ASTs, and decision structures—depend on clean DFS/BFS traversals.',
  $dsa${"title":"Computing depth and diameter on [1 -> (2, 3), 2 -> (4, 5)]","input":"root = 1, left = 2 (children 4, 5), right = 3","trace":["Leaves 4, 5, 3 each have depth 1.","Node 2: left=1, right=1 -> candidate diameter=2, returns depth=2.","Node 1: left=2, right=1 -> candidate diameter=2+1=3, returns depth=3."],"output":"Max Depth = 3, Diameter = 3 edges"}$dsa$::jsonb,
  $dsa$["Problem involves TreeNode with left/right references asking for depth, diameter, symmetry, or paths.","Asked for level-by-level grouping or minimum depth -> use ArrayDeque BFS."]$dsa$::jsonb,
  'binary_tree',
  $dsa$[{"title":"Choose DFS vs BFS","detail":"Use recursive DFS for subtree height/diameter; use `ArrayDeque` BFS for level order."},{"title":"Return height while updating diameter field","detail":"At each node compute left = depth(node.left), right = depth(node.right), update best = Math.max(best, left + right), and return 1 + Math.max(left, right)."}]$dsa$::jsonb,
  $dsa$["DFS uses O(h) recursion space; BFS uses O(width) queue space.","Bottom-up DFS calculates diameter in O(n) instead of O(n²)."]$dsa$::jsonb,
  $dsa$["Recomputing height inside every node for Diameter, making runtime O(n²).","Forgetting `int size = q.size();` snapshot before looping over a BFS level."]$dsa$::jsonb,
  $dsa${"java":"class TreeNode {\n    int val;\n    TreeNode left, right;\n    TreeNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    private int best = 0;\n\n    public int diameterOfBinaryTree(TreeNode root) {\n        best = 0;\n        depth(root);\n        return best;\n    }\n\n    private int depth(TreeNode node) {\n        if (node == null) {\n            return 0;\n        }\n        int left = depth(node.left);\n        int right = depth(node.right);\n        best = Math.max(best, left + right);\n        return 1 + Math.max(left, right);\n    }\n}"}$dsa$::jsonb,
  'O(n)',
  'O(h) DFS / O(n) BFS',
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
  (select id from public.roadmap_stages where slug = 'trees'),
  'binary-search-trees',
  'Binary Search Trees (BST)',
  'Trees & Heaps',
  'Use strict long ancestor bounds (low, high) and sorted In-Order traversals on BSTs.',
  'A BST freezes Binary Search into tree pointers—every left descendant is strictly smaller and every right descendant is strictly larger.',
  'In a valid BST, every value in the entire left subtree must be `< node.val`, and every value in the entire right subtree must be `> node.val`. Passing `(long low, long high)` bounds down validates this invariant safely even at `Integer.MIN_VALUE` and `Integer.MAX_VALUE`.',
  'Enables O(h) search, LCA lookup without parent pointers, and O(h + k) Kth-smallest queries without sorting.',
  $dsa${"title":"Validating root=5, left=1, right=4","input":"5 -> (left: 1, right: 4)","trace":["Root 5 checked in (-inf, +inf) -> valid.","Left child 1 checked in (-inf, 5) -> valid.","Right child 4 checked in (5, +inf) -> 4 <= 5 -> invalid!"],"output":"false"}$dsa$::jsonb,
  $dsa$["Problem specifies a Binary Search Tree (BST) rather than a general binary tree.","Asked for Kth smallest element, BST validation, or Lowest Common Ancestor in a BST."]$dsa$::jsonb,
  'bst',
  $dsa$[{"title":"Pass inherited (long low, long high) bounds top-down","detail":"Left child narrows `high = node.val`; right child narrows `low = node.val`."},{"title":"Walk In-Order (Left -> Node -> Right) for sorted order","detail":"Stop as soon as k nodes have been visited for Kth Smallest."}]$dsa$::jsonb,
  $dsa$["In-Order traversal of any BST produces sorted ascending values.","Use `long` sentinel bounds in Java so nodes equal to `Integer.MIN_VALUE` or `Integer.MAX_VALUE` pass."]$dsa$::jsonb,
  $dsa$["Only checking immediate children (`left.val < root.val < right.val`) misses invalid deep grandchildren.","Using `Integer.MIN_VALUE` / `Integer.MAX_VALUE` as exclusive bounds instead of `Long.MIN_VALUE` / `Long.MAX_VALUE`."]$dsa$::jsonb,
  $dsa${"java":"class TreeNode {\n    int val;\n    TreeNode left, right;\n    TreeNode(int val) { this.val = val; }\n}\n\nclass Solution {\n    public boolean isValidBST(TreeNode root) {\n        return validate(root, Long.MIN_VALUE, Long.MAX_VALUE);\n    }\n\n    private boolean validate(TreeNode node, long low, long high) {\n        if (node == null) {\n            return true;\n        }\n        if (node.val <= low || node.val >= high) {\n            return false;\n        }\n        return validate(node.left, low, node.val)\n            && validate(node.right, node.val, high);\n    }\n}"}$dsa$::jsonb,
  'O(h) search / O(n) validate',
  'O(h)',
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
  (select id from public.roadmap_stages where slug = 'heaps'),
  'heaps-and-priority-queues',
  'Heaps, Priority Queues & Top-K Problems',
  'Trees & Heaps',
  'Peek the smallest or largest item in O(1) and push/pop priorities in O(log k) with Java PriorityQueue.',
  'To track the top 3 marathon times without storing everyone, keep a 3-slot Min Heap and evict the slowest of the 3 whenever a faster runner crosses.',
  'A Binary Heap is a complete tree stored in an array where parents are smaller than children (Min Heap). Java''s `PriorityQueue<Integer>` is a Min Heap by default—maintaining size K gives the Kth Largest element at `minHeap.peek()` in O(n log k) time.',
  'Powers Top-K streaming queries, K-way list merges, task scheduling, and Dijkstra''s shortest path.',
  $dsa${"title":"Finding 3rd largest in stream [4, 5, 8, 2]","input":"nums = [4, 5, 8, 2], k = 3","trace":["offer 4, 5, 8 -> heap=[4, 5, 8] (size 3, peek=4)","offer 2 -> heap=[2, 4, 5, 8] (size 4 > 3) -> poll 2 -> heap=[4, 5, 8]","Return minHeap.peek() = 4 (3rd largest!)"],"output":"4"}$dsa$::jsonb,
  $dsa$["Problem asks for Kth largest/smallest, Top-K frequent, median of stream, or merging K sorted lists.","You repeatedly need the current minimum/maximum while inserting dynamically."]$dsa$::jsonb,
  'heap',
  $dsa$[{"title":"Keep heap size capped at k","detail":"Call `minHeap.offer(num)`; if `minHeap.size() > k`, call `minHeap.poll()` to discard the smallest."},{"title":"Use Collections.reverseOrder() for a Max Heap in Java","detail":"Write `new PriorityQueue<>(Collections.reverseOrder())` or `(a, b) -> Integer.compare(b, a)` instead of negating ints."}]$dsa$::jsonb,
  $dsa$["Top-K Largest uses a size-K Min Heap; Top-K Smallest uses a size-K Max Heap.","Peek O(1), `offer`/`poll` O(log k)."]$dsa$::jsonb,
  $dsa$["Using a Max Heap of size n when a size-k Min Heap saves both time and memory.","Writing comparator `(a, b) -> b - a`, which overflows on extreme integers (always use `Integer.compare(b, a)`)."]$dsa$::jsonb,
  $dsa${"java":"import java.util.PriorityQueue;\n\nclass Solution {\n    public int findKthLargest(int[] nums, int k) {\n        PriorityQueue<Integer> minHeap = new PriorityQueue<>();\n        for (int num : nums) {\n            minHeap.offer(num);\n            if (minHeap.size() > k) {\n                minHeap.poll();\n            }\n        }\n        return minHeap.peek();\n    }\n}"}$dsa$::jsonb,
  'O(n log k)',
  'O(k)',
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
  (select id from public.roadmap_stages where slug = 'graphs'),
  'graphs-bfs-dfs',
  'Graphs: BFS, DFS & Grid Components',
  'Graphs & DSU',
  'Traverse networks and 2D grids safely without infinite loops using a visited boolean array or HashSet.',
  'Unlike trees, graphs can loop in circles—always mark a room visited the moment you step toward it so you never walk in circles.',
  'Graphs store vertices and edges as adjacency lists (`List<List<Integer>>` or `Map<Integer, List<Integer>>`) or implicit 2D `char[][]` grids. DFS explores connected components recursively; BFS spreads outward in waves via `ArrayDeque` to find shortest unweighted distances.',
  'Models maps, social networks, grids, and state transitions where edges connect arbitrarily.',
  $dsa${"title":"Counting islands on a 2x3 grid","input":"grid = [['1','1','0'], ['0','0','1']]","trace":["(0,0) is '1' -> islands=1 -> DFS sinks (0,0) and (0,1) to '0'","(1,2) is '1' -> islands=2 -> DFS sinks (1,2) to '0'"],"output":"2 islands"}$dsa$::jsonb,
  $dsa$["2D grid flood fill, connected islands, cloning graphs, or shortest steps without edge weights.","Simultaneous spreading from multiple sources (Multi-Source BFS)."]$dsa$::jsonb,
  'graph_bfs_dfs',
  $dsa$[{"title":"Mark visited on enqueue in BFS","detail":"Record a node as visited immediately when calling `q.offer(...)`—not when polling."},{"title":"Iterate 4 grid directions cleanly","detail":"Loop over `static final int[][] DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};` and check bounds first."}]$dsa$::jsonb,
  $dsa$["Graph BFS and DFS run in O(V + E) time.","Multi-source BFS enqueues all initial sources at step 0."]$dsa$::jsonb,
  $dsa$["Marking nodes visited on poll instead of offer in BFS, causing duplicate queue entries and TLE.","Comparing grid characters with double quotes `\"1\"` instead of single-quoted char `'1'`."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    private static final int[][] DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};\n\n    public int numIslands(char[][] grid) {\n        int rows = grid.length;\n        int cols = grid[0].length;\n        int islands = 0;\n\n        for (int r = 0; r < rows; r++) {\n            for (int c = 0; c < cols; c++) {\n                if (grid[r][c] == '1') {\n                    islands++;\n                    dfs(grid, r, c);\n                }\n            }\n        }\n        return islands;\n    }\n\n    private void dfs(char[][] grid, int r, int c) {\n        if (r < 0 || c < 0 || r >= grid.length || c >= grid[0].length || grid[r][c] != '1') {\n            return;\n        }\n        grid[r][c] = '0';\n        for (int[] d : DIRS) {\n            dfs(grid, r + d[0], c + d[1]);\n        }\n    }\n}"}$dsa$::jsonb,
  'O(V + E)',
  'O(V)',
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
  (select id from public.roadmap_stages where slug = 'graphs'),
  'topological-sort-and-union-find',
  'Cycle Detection, Topological Sort & Shortest Paths',
  'Graphs & DSU',
  'Order prerequisites with Kahn''s algorithm, detect directed cycles, and run Dijkstra for weighted paths.',
  'Take courses with zero unmet prerequisites first; each finished course reduces waiting neighbors'' prerequisite counts until all unlock—or a cycle gets stuck.',
  'Kahn''s Topological Sort tracks incoming edge counts (`indegree[]`) in a directed graph: processing fewer than V nodes proves a cycle exists. For weighted graphs with non-negative weights, Dijkstra uses a `PriorityQueue<int[]>` Min Heap to settle shortest paths greedily.',
  'Solves dependency scheduling, build orders, deadlock detection, and network routing delays.',
  $dsa${"title":"Course Schedule: 2 courses, [1, 0] (0 before 1)","input":"numCourses = 2, prerequisites = [[1, 0]]","trace":["adj[0] = [1], indegree = [0, 1]","Queue starts with [0] (indegree 0)","Poll 0 (taken=1) -> decrement indegree[1] to 0 -> offer 1","Poll 1 (taken=2) -> taken == 2 -> true!"],"output":"true"}$dsa$::jsonb,
  $dsa$["Directed dependencies, prerequisites, or 'can finish all tasks' -> Kahn's Topological Sort.","Weighted graph asking for minimum time/cost with positive edge weights -> Dijkstra."]$dsa$::jsonb,
  'topo_sort',
  $dsa$[{"title":"Build adjacency list and indegree array","detail":"For `[course, prereq]`, add directed edge `prereq -> course` and increment `indegree[course]++`."},{"title":"Poll 0-indegree nodes via BFS","detail":"Decrement neighbors' indegree; enqueue any neighbor reaching 0."}]$dsa$::jsonb,
  $dsa$["If processed count < V, the directed graph contains a cycle.","Dijkstra runs in O(E log V) for non-negative weights."]$dsa$::jsonb,
  $dsa$["Reversing edge direction when reading `[course, prereq]` pairs.","Using Dijkstra when edges can have negative weights."]$dsa$::jsonb,
  $dsa${"java":"import java.util.ArrayDeque;\nimport java.util.ArrayList;\nimport java.util.Deque;\nimport java.util.List;\n\nclass Solution {\n    public boolean canFinish(int numCourses, int[][] prerequisites) {\n        List<List<Integer>> adj = new ArrayList<>();\n        for (int i = 0; i < numCourses; i++) {\n            adj.add(new ArrayList<>());\n        }\n        int[] indegree = new int[numCourses];\n        for (int[] edge : prerequisites) {\n            int course = edge[0], pre = edge[1];\n            adj.get(pre).add(course);\n            indegree[course]++;\n        }\n\n        Deque<Integer> q = new ArrayDeque<>();\n        for (int i = 0; i < numCourses; i++) {\n            if (indegree[i] == 0) {\n                q.offer(i);\n            }\n        }\n\n        int taken = 0;\n        while (!q.isEmpty()) {\n            int curr = q.poll();\n            taken++;\n            for (int nxt : adj.get(curr)) {\n                if (--indegree[nxt] == 0) {\n                    q.offer(nxt);\n                }\n            }\n        }\n        return taken == numCourses;\n    }\n}"}$dsa$::jsonb,
  'O(V + E) / O(E log V)',
  'O(V + E)',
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
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  'disjoint-set-union',
  'Disjoint Set Union (Union-Find)',
  'Graphs & DSU',
  'Merge groups dynamically and detect undirected cycles in nearly O(1) per operation.',
  'When two companies merge, one CEO reports to the other; path compression lets every worker jump directly to the top CEO next time.',
  'Disjoint Set Union (DSU) maintains disjoint groups using `int[] parent` and `int[] rank` arrays. `find(x)` flattens paths toward the root representative, while `union(a, b)` attaches the shorter tree under the taller one.',
  'Tracks connected components dynamically as edges arrive and flags undirected cycle edges immediately without re-running DFS.',
  $dsa${"title":"Detecting redundant edge in triangle [[1,2],[1,3],[2,3]]","input":"edges = [[1,2], [1,3], [2,3]]","trace":["union(1, 2): roots 1 != 2 -> merge -> parent[2]=1","union(1, 3): roots 1 != 3 -> merge -> parent[3]=1","union(2, 3): find(2)=1 == find(3)=1 -> already connected! Return [2,3]."],"output":"[2, 3]"}$dsa$::jsonb,
  $dsa$["Undirected edges arrive dynamically and you ask 'are A and B connected?' or 'which edge forms a cycle?'.","Counting connected provinces/components or implementing Kruskal's MST."]$dsa$::jsonb,
  'dsu',
  $dsa$[{"title":"Path compression inside find(x)","detail":"Recursively assign `parent[x] = find(parent[x]);` when `parent[x] != x`."},{"title":"Union by rank","detail":"Compare roots `ra = find(a)` and `rb = find(b)`. If equal, return false (cycle); else attach smaller rank under larger."}]$dsa$::jsonb,
  $dsa$["Path compression + union by rank runs in amortized O(α(n)) ≈ O(1).","`union(a, b)` returning false detects undirected cycles cleanly."]$dsa$::jsonb,
  $dsa$["Connecting `parent[a] = b` instead of connecting their roots `ra` and `rb`."]$dsa$::jsonb,
  $dsa${"java":"class UnionFind {\n    private final int[] parent;\n    private final int[] rank;\n\n    public UnionFind(int n) {\n        parent = new int[n];\n        rank = new int[n];\n        for (int i = 0; i < n; i++) {\n            parent[i] = i;\n        }\n    }\n\n    public int find(int x) {\n        if (parent[x] != x) {\n            parent[x] = find(parent[x]);\n        }\n        return parent[x];\n    }\n\n    public boolean union(int a, int b) {\n        int ra = find(a);\n        int rb = find(b);\n        if (ra == rb) {\n            return false;\n        }\n        if (rank[ra] < rank[rb]) {\n            int tmp = ra;\n            ra = rb;\n            rb = tmp;\n        }\n        parent[rb] = ra;\n        if (rank[ra] == rank[rb]) {\n            rank[ra]++;\n        }\n        return true;\n    }\n}"}$dsa$::jsonb,
  'O(α(n)) ≈ O(1) per op',
  'O(n)',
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
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  'greedy-algorithms',
  'Greedy Choices & Interval Scheduling',
  'DP & Greedy',
  'Pick the locally best option (such as earliest ending interval) when no future trade-off can beat it.',
  'To fit the most meetings into one room, always pick the meeting that finishes earliest so the room opens up as soon as possible.',
  'Greedy algorithms commit to the best immediate choice without backtracking. Sorting intervals with `Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]))` handles merging overlaps, sorting by `a[1]` maximizes non-overlapping intervals, and Kadane''s algorithm discards negative subarray prefixes.',
  'Achieves O(n) or O(n log n) solutions without building a full Dynamic Programming table.',
  $dsa${"title":"Maximum Subarray (Kadane's) on [-2, 1, -3, 4, -1, 2]","input":"nums = [-2, 1, -3, 4, -1, 2]","trace":["-2 -> curr=-2, best=-2","1  -> curr=Math.max(1, -2+1)=1, best=1 (dropped negative prefix!)","-3 -> curr=-2, best=1","4  -> curr=4, best=4","-1 -> curr=3, best=4; then 2 -> curr=5, best=5"],"output":"5 (subarray [4, -1, 2])"}$dsa$::jsonb,
  $dsa$["Intervals problem (merge, schedule, remove minimum overlaps) after sorting by start or end.","Optimization where discarding a worse prefix strictly helps (Kadane's, Jump Game reachability)."]$dsa$::jsonb,
  'greedy_intervals',
  $dsa$[{"title":"Choose the right interval sort key","detail":"Sort by `start` (`a[0]`) to merge overlaps; sort by `end` (`a[1]`) when picking non-overlapping intervals."},{"title":"Sanity-check with a small counterexample","detail":"Verify whether an early greedy choice could block a better later combination (if yes, use DP instead)."}]$dsa$::jsonb,
  $dsa$["Kadane's resets `curr = Math.max(num, curr + num)` in O(1) space.","Interval scheduling sorts by finish time ascending with `Integer.compare`."]$dsa$::jsonb,
  $dsa$["Sorting by start time instead of end time on Non-overlapping Intervals."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int maxSubArray(int[] nums) {\n        int curr = nums[0];\n        int best = nums[0];\n        for (int i = 1; i < nums.length; i++) {\n            curr = Math.max(nums[i], curr + nums[i]);\n            best = Math.max(best, curr);\n        }\n        return best;\n    }\n}"}$dsa$::jsonb,
  'O(n) / O(n log n)',
  'O(1) to O(n)',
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
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'dynamic-programming-1d-2d',
  'Dynamic Programming: Memoization, Tabulation, 1D & 2D',
  'DP & Greedy',
  'Save answers to overlapping subproblems instead of recomputing them exponentially.',
  'If someone asks for 1+1+1+1+1 (=5) and then writes ''+ 1'', you remember 5 and say 6 instead of recounting from scratch.',
  'Dynamic Programming applies when optimal answers build from optimal sub-answers that overlap repeatedly. Define what `dp[i]` means in plain words, write the recurrence transition and base cases, then compute top-down (memoization with `Integer[]` or `HashMap`) or bottom-up (tabulation `int[]`).',
  'Reduces exponential O(2ⁿ) recursive searches down to fast polynomial O(n) or O(n²) table scans.',
  $dsa${"title":"House Robber on [2, 7, 9, 3]","input":"nums = [2, 7, 9, 3]","trace":["Start: rob1=0, rob2=0","House 2: best=Math.max(0, 2+0)=2  -> rob1=0, rob2=2","House 7: best=Math.max(2, 7+0)=7  -> rob1=2, rob2=7","House 9: best=Math.max(7, 9+2)=11 -> rob1=7, rob2=11","House 3: best=Math.max(11, 3+7)=11 -> return 11"],"output":"11 (houses 2 + 9)"}$dsa$::jsonb,
  $dsa$["Asked for 'number of ways', 'minimum/maximum cost', or 'can we reach target' where greedy counterexamples fail.","Choices at index i depend on solutions at i - 1, i - 2, or two string prefixes (i, j)."]$dsa$::jsonb,
  'dp_table',
  $dsa$[{"title":"Write the state definition first","detail":"Example: `dp[i]` = max loot considering houses `0..i`."},{"title":"Write transition and base case","detail":"`dp[i] = Math.max(dp[i - 1], nums[i] + dp[i - 2])` (skip vs rob)."},{"title":"Compress memory when possible","detail":"When `dp[i]` only reads `i - 1` and `i - 2`, keep two variables (`rob1`, `rob2`) in O(1) space."}]$dsa$::jsonb,
  $dsa$["Top-Down = Recursion + Cache (`Integer[] memo`); Bottom-Up = Loop filling `int[] dp`.","Never code loops before stating what `dp[state]` represents."]$dsa$::jsonb,
  $dsa$["Allocating size n instead of n + 1 when index 0 represents empty input or amount 0."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int rob(int[] nums) {\n        int rob1 = 0;\n        int rob2 = 0;\n        for (int money : nums) {\n            int best = Math.max(rob2, money + rob1);\n            rob1 = rob2;\n            rob2 = best;\n        }\n        return rob2;\n    }\n}"}$dsa$::jsonb,
  'O(n) 1D / O(m·n) 2D',
  'O(1) to O(m·n)',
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
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  'knapsack-and-subsequences',
  'Knapsack & Subsequence DP Patterns',
  'DP & Greedy',
  'Solve subset-sum (0/1 Knapsack), unbounded Coin Change, and 2D Longest Common Subsequence tables.',
  'In 0/1 Knapsack each item is used at most once, so fill capacities backward; in Coin Change coins are unlimited, so fill amounts forward.',
  'Knapsack DP tracks whether/how a target sum is reached using a set of items. 2D Subsequence DP aligns prefixes `s1.substring(0, i)` and `s2.substring(0, j)` by matching characters (`1 + dp[i - 1][j - 1]`) or skipping one character (`Math.max(dp[i - 1][j], dp[i][j - 1])`).',
  'Covers the two largest intermediate DP problem families: target-sum partitions/coins and string similarity.',
  $dsa${"title":"Coin Change for coins = [1, 2, 5], amount = 6","input":"coins = [1, 2, 5], amount = 6","trace":["dp[0]=0; dp[1]=1 (1); dp[2]=1 (2); dp[3]=2 (2+1)","dp[4]=2 (2+2); dp[5]=1 (5); dp[6]=Math.min(1+dp[5], Math.min(1+dp[4], 1+dp[1])) = 2 (5+1)"],"output":"2 coins"}$dsa$::jsonb,
  $dsa$["Choosing items/coins to hit an exact target sum (0/1 subset vs unlimited reuse).","Comparing two strings for longest common subsequence or edit steps."]$dsa$::jsonb,
  'knapsack',
  $dsa$[{"title":"Pick loop direction carefully for 1D Knapsack","detail":"Iterate downward (`for (int t = target; t >= num; t--)`) for 0/1 Knapsack; upward (`for (int a = coin; a <= amount; a++)`) for Unbounded."},{"title":"Build new int[m + 1][n + 1] for 2D string DP","detail":"Row 0 and column 0 represent empty prefixes initialized to 0 automatically in Java."}]$dsa$::jsonb,
  $dsa$["0/1 Knapsack loops capacity backward; Unbounded loops forward.","2D LCS transitions: match -> `1 + diag`, mismatch -> `Math.max(top, left)`."]$dsa$::jsonb,
  $dsa$["Looping capacity forward in 0/1 Knapsack and accidentally reusing the same element multiple times."]$dsa$::jsonb,
  $dsa${"java":"import java.util.Arrays;\n\nclass Solution {\n    public int coinChange(int[] coins, int amount) {\n        int[] dp = new int[amount + 1];\n        Arrays.fill(dp, amount + 1);\n        dp[0] = 0;\n        for (int a = 1; a <= amount; a++) {\n            for (int coin : coins) {\n                if (coin <= a) {\n                    dp[a] = Math.min(dp[a], 1 + dp[a - coin]);\n                }\n            }\n        }\n        return dp[amount] > amount ? -1 : dp[amount];\n    }\n}"}$dsa$::jsonb,
  'O(n · target) / O(m · n)',
  'O(target) / O(m · n)',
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
  'A Trie stores strings as paths from a root `TrieNode` where each edge represents a character and each node tracks a `boolean isEnd` flag. Inserting or querying a word takes time proportional only to word length L.',
  'Powers autocomplete, prefix matching, wildcard dictionary search, and fast word-board pruning.',
  $dsa${"title":"Inserting 'app' then 'apple', querying startsWith('ap') and search('ap')","input":"insert(\"app\"), insert(\"apple\")","trace":["Walk 'a' -> 'p' -> 'p' (isEnd=true) -> 'l' -> 'e' (isEnd=true)","startsWith(\"ap\"): reaches 'p' node -> true","search(\"ap\"): reaches 'p' node, but isEnd is false -> false"],"output":"startsWith=true, search=false"}$dsa$::jsonb,
  $dsa$["Asked to design autocomplete, prefix search, word dictionary with '.' wildcards, or match many words on a grid."]$dsa$::jsonb,
  'trie',
  $dsa$[{"title":"Define TrieNode with HashMap (or TrieNode[26]) and boolean isEnd","detail":"Use `TrieNode[26]` for lowercase-only speed or `Map<Character, TrieNode>` for arbitrary Unicode characters."},{"title":"Check isEnd only for exact search","detail":"Prefix queries (`startsWith`) return true as soon as all characters exist in the path."}]$dsa$::jsonb,
  $dsa$["Insert, exact search, and prefix search all run in O(L) time.","`isEnd` separates complete words from prefixes."]$dsa$::jsonb,
  $dsa$["Forgetting to check `node.isEnd` in `search()`, causing prefixes to count as full words."]$dsa$::jsonb,
  $dsa${"java":"import java.util.HashMap;\nimport java.util.Map;\n\nclass Trie {\n    private static class TrieNode {\n        Map<Character, TrieNode> children = new HashMap<>();\n        boolean isEnd = false;\n    }\n\n    private final TrieNode root = new TrieNode();\n\n    public void insert(String word) {\n        TrieNode node = root;\n        for (int i = 0; i < word.length(); i++) {\n            node = node.children.computeIfAbsent(word.charAt(i), k -> new TrieNode());\n        }\n        node.isEnd = true;\n    }\n\n    public boolean search(String word) {\n        TrieNode node = walk(word);\n        return node != null && node.isEnd;\n    }\n\n    public boolean startsWith(String prefix) {\n        return walk(prefix) != null;\n    }\n\n    private TrieNode walk(String s) {\n        TrieNode node = root;\n        for (int i = 0; i < s.length(); i++) {\n            node = node.children.get(s.charAt(i));\n            if (node == null) {\n                return null;\n            }\n        }\n        return node;\n    }\n}"}$dsa$::jsonb,
  'O(L) per operation',
  'O(total chars)',
  27,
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
  'Use XOR cancellation, unsigned shifts, and n & (n - 1) bit-clearing for O(1)-space solutions.',
  'XOR acts like toggling a light switch twice: flipping the same number twice cancels to 0 (`x ^ x = 0`), leaving any unpaired value alone.',
  'Bitwise operators inspect and manipulate binary bits directly. Essential identities include `x ^ x = 0`, `x ^ 0 = x`, `(n & 1)` for parity, and `n & (n - 1)` to clear the lowest set 1-bit. In Java, `int` is fixed 32-bit signed two''s complement—use `>>>` for logical unsigned right shift.',
  'Finds unique unpaired elements in O(1) memory, counts bits in O(set bits), and represents small subsets as integer bitmasks.',
  $dsa${"title":"Finding the single unpaired number in [4, 1, 2, 1, 2]","input":"nums = [4, 1, 2, 1, 2]","trace":["0 ^ 4 = 4","4 ^ 1 ^ 2 ^ 1 ^ 2 = 4 ^ (1^1) ^ (2^2) = 4 ^ 0 ^ 0 = 4"],"output":"4"}$dsa$::jsonb,
  $dsa$["Every number appears twice except one (or missing number 0..n), and O(1) space is required.","Counting 1-bits, testing powers of two (`n > 0 && (n & (n - 1)) == 0`), or bitmask states."]$dsa$::jsonb,
  'bit_ops',
  $dsa$[{"title":"XOR all elements for single-unique tasks","detail":"Start with `int acc = 0;` and compute `acc ^= num;`."},{"title":"Use `n & (n - 1)` to drop the lowest 1-bit","detail":"Each loop iteration strips one set bit until `n == 0`."}]$dsa$::jsonb,
  $dsa$["`x ^ x = 0` and `x ^ 0 = x`.","`n & (n - 1)` clears the lowest set bit (even for negative `int`s)."]$dsa$::jsonb,
  $dsa$["Omitting parentheses around bitwise checks: `==` binds tighter than `&`, so write `(n & 1) == 0`.","Using signed shift `>>` instead of unsigned shift `>>>` when shifting negative 32-bit `int` values."]$dsa$::jsonb,
  $dsa${"java":"class Solution {\n    public int singleNumber(int[] nums) {\n        int acc = 0;\n        for (int num : nums) {\n            acc ^= num;\n        }\n        return acc;\n    }\n\n    public int countOnes(int n) {\n        int count = 0;\n        while (n != 0) {\n            n &= (n - 1);\n            count++;\n        }\n        return count;\n    }\n}"}$dsa$::jsonb,
  'O(1) to O(n)',
  'O(1)',
  28,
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
  'Fenwick Trees (BIT) & Dynamic Prefix Sums',
  'Specialized & Advanced',
  'Handle point updates and range sum queries in O(log n) using compact 1-indexed bit jumps.',
  'Plain prefix sums query fast (O(1)) but update slowly (O(n)); a Fenwick Tree stores overlapping power-of-two blocks so both update and query take O(log n).',
  'A Fenwick Tree (Binary Indexed Tree) maintains 1-indexed prefix sums in O(n) space by jumping via the lowest set bit `i & -i`. It is shorter and faster to write than a Segment Tree whenever the operation is invertible (like sums or frequencies).',
  'Essential for mutable prefix sums, coordinate-compressed inversion counts, and counting smaller elements after self.',
  $dsa${"title":"Updating index 1 from 3 -> 5 in [1, 3, 5] and querying sum(0..2)","input":"nums = [1, 3, 5], update(1, 5), sumRange(0, 2)","trace":["Initial sum(0..2) = 9.","delta = 5 - 3 = +2; Fenwick adds +2 at 1-based idx 2 -> idx 4 (if <= n).","sumRange(0, 2) = prefix(3) = bit[3] + bit[2] = 5 + 6 = 11."],"output":"11"}$dsa$::jsonb,
  $dsa$["Array values undergo point updates interleaved with frequent range sum/frequency queries.","Counting inversions or smaller elements after self dynamically."]$dsa$::jsonb,
  'segment_tree',
  $dsa$[{"title":"Keep Fenwick Tree 1-indexed","detail":"Use `int i = index + 1;` so `i & -i` is never stuck at 0."},{"title":"Propagate updates up (`i += i & -i`), queries down (`i -= i & -i`)","detail":"Each loop takes at most `log2(n)` bit jumps."}]$dsa$::jsonb,
  $dsa$["Both point updates and prefix queries run in O(log n) with only O(n) memory.","Use a Segment Tree instead when you need non-invertible queries like range min or max."]$dsa$::jsonb,
  $dsa$["Using 0-based indexing in a Fenwick Tree (`0 & -0 == 0` loops forever)."]$dsa$::jsonb,
  $dsa${"java":"class FenwickTree {\n    private final int n;\n    private final int[] nums;\n    private final int[] bit;\n\n    public FenwickTree(int[] input) {\n        this.n = input.length;\n        this.nums = new int[n];\n        this.bit = new int[n + 1];\n        for (int i = 0; i < n; i++) {\n            update(i, input[i]);\n        }\n    }\n\n    public void update(int index, int val) {\n        int delta = val - nums[index];\n        nums[index] = val;\n        for (int i = index + 1; i <= n; i += i & -i) {\n            bit[i] += delta;\n        }\n    }\n\n    private int prefix(int index) {\n        int total = 0;\n        for (int i = index + 1; i > 0; i -= i & -i) {\n            total += bit[i];\n        }\n        return total;\n    }\n\n    public int sumRange(int left, int right) {\n        return prefix(right) - (left > 0 ? prefix(left - 1) : 0);\n    }\n}"}$dsa$::jsonb,
  'O(log n) update & query',
  'O(n)',
  29,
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
  'segment-trees-range-queries',
  'Segment Trees for Range Queries',
  'Specialized & Advanced',
  'Answer range sum, min, or max queries alongside point updates in O(log n) using a recursive binary tree over array intervals.',
  'Like a tournament bracket where each parent stores the combined winner (sum, min, or max) of its left and right halves—updating one leaf only recalculates its O(log n) ancestors.',
  'A Segment Tree stores an array''s hierarchical halves inside `int[] tree = new int[4 * n]`. Node `node` covers `[l, r]`, with left child `2 * node` covering `[l, mid]` and right child `2 * node + 1` covering `[mid + 1, r]`. Unlike Fenwick Trees, Segment Trees directly support non-invertible operations such as range minimum and maximum.',
  'Powers range-max DP speedups (Longest Increasing Subsequence II), dynamic range minimum queries, and lazy-propagation range updates.',
  $dsa${"title":"Querying sum(1..3) on [2, 5, 1, 4]","input":"nums = [2, 5, 1, 4], query(1, 3)","trace":["Root node 1 [0..3] = 12 splits into node 2 [0..1] = 7 and node 3 [2..3] = 5","Query [1..3] vs node 2 [0..1]: partial overlap -> recurse left [0..0] (0) + right [1..1] (5)","Query [1..3] vs node 3 [2..3]: fully covered! Return 5 immediately","Combine 5 + 5 = 10 (5 + 1 + 4)"],"output":"10"}$dsa$::jsonb,
  $dsa$["Point updates mixed with range minimum, range maximum, range GCD, or range sum queries.","Speeding up DP transitions that query the best value across a contiguous index/value interval."]$dsa$::jsonb,
  'segment_tree',
  $dsa$[{"title":"Build bottom-up in O(n)","detail":"Allocate `new int[4 * n]` (for `n > 0`). Leaves store `nums[l]`; parents combine `tree[2 * node]` and `tree[2 * node + 1]`."},{"title":"Handle 3 overlap cases in query(node, l, r, ql, qr)","detail":"No overlap -> return identity (0 for sum, `Integer.MIN_VALUE` for max); full overlap -> return `tree[node]`; partial -> merge both children."}]$dsa$::jsonb,
  $dsa$["Allocating `4 * n` prevents index-out-of-bounds for any non-power-of-two array size.","Swap `+` for `Math.max` (identity `Integer.MIN_VALUE`) or `Math.min` (identity `Integer.MAX_VALUE`) effortlessly."]$dsa$::jsonb,
  $dsa$["Allocating only `2 * n` for a recursive 1-indexed Segment Tree (can overflow for non-power-of-two sizes).","Forgetting to return the neutral identity value (`0` for sum, `Integer.MIN_VALUE` for max) on disjoint segments."]$dsa$::jsonb,
  $dsa${"java":"class SegmentTree {\n    private final int n;\n    private final int[] tree;\n\n    public SegmentTree(int[] nums) {\n        this.n = nums.length;\n        this.tree = new int[4 * Math.max(1, n)];\n        if (n > 0) {\n            build(1, 0, n - 1, nums);\n        }\n    }\n\n    private void build(int node, int l, int r, int[] nums) {\n        if (l == r) {\n            tree[node] = nums[l];\n            return;\n        }\n        int mid = l + (r - l) / 2;\n        build(2 * node, l, mid, nums);\n        build(2 * node + 1, mid + 1, r, nums);\n        tree[node] = tree[2 * node] + tree[2 * node + 1];\n    }\n\n    public void update(int idx, int val) {\n        update(1, 0, n - 1, idx, val);\n    }\n\n    private void update(int node, int l, int r, int idx, int val) {\n        if (l == r) {\n            tree[node] = val;\n            return;\n        }\n        int mid = l + (r - l) / 2;\n        if (idx <= mid) {\n            update(2 * node, l, mid, idx, val);\n        } else {\n            update(2 * node + 1, mid + 1, r, idx, val);\n        }\n        tree[node] = tree[2 * node] + tree[2 * node + 1];\n    }\n\n    public int query(int ql, int qr) {\n        return query(1, 0, n - 1, ql, qr);\n    }\n\n    private int query(int node, int l, int r, int ql, int qr) {\n        if (qr < l || r < ql) {\n            return 0;\n        }\n        if (ql <= l && r <= qr) {\n            return tree[node];\n        }\n        int mid = l + (r - l) / 2;\n        return query(2 * node, l, mid, ql, qr)\n            + query(2 * node + 1, mid + 1, r, ql, qr);\n    }\n}"}$dsa$::jsonb,
  'O(n) build, O(log n) update & query',
  'O(n)',
  30,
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
  'Bellman-Ford & Hop-Limited Shortest Paths',
  'Specialized & Advanced',
  'Solve K-stop and negative-edge shortest paths using snapshot wave relaxations.',
  'Bellman-Ford relaxes flight routes wave by wave from a copy of the prior round so a 1-stop round never cheats into chaining 2 stops.',
  'Bellman-Ford runs K + 1 relaxation rounds over all directed edges using `Arrays.copyOf(dist, n)` from the prior round. Running V - 1 rounds handles negative edge weights (and one extra round detects negative cycles); Floyd-Warshall solves all-pairs shortest paths in O(V³) for small graphs.',
  'Solves shortest paths with hop limits or negative weights where plain Dijkstra''s greedy settlement fails.',
  $dsa${"title":"1-stop flight check from 0 -> 2 via 0->1 ($100), 1->2 ($100), 0->2 ($500)","input":"k = 1 stop, src = 0, dst = 2","trace":["Round 0 (0 stops / 1 edge): dist=[0, 100, 500]","Round 1 (1 stop / 2 edges): relax 1->2 from prior dist[1]=100 -> dist[2] = Math.min(500, 100+100) = 200"],"output":"$200"}$dsa$::jsonb,
  $dsa$["'Cheapest path within at most K stops' or graphs with negative edge weights -> Bellman-Ford.","Small graph (n <= 100) asking for shortest paths between EVERY pair of nodes -> Floyd-Warshall."]$dsa$::jsonb,
  'mst_bellman',
  $dsa$[{"title":"Copy dist before each Bellman-Ford wave","detail":"Read from `dist` and write into `int[] next = Arrays.copyOf(dist, n);` so each round adds at most 1 edge."},{"title":"Guard against INF overflow","detail":"Check `dist[u] != INF` before computing `dist[u] + price`."}]$dsa$::jsonb,
  $dsa$["Bellman-Ford snapshot prevents chaining multiple hops in one round.","Use `Integer.MAX_VALUE / 2` as safe `INF` in Java."]$dsa$::jsonb,
  $dsa$["Modifying `dist` in-place during Bellman-Ford when restricted to K stops.","Adding edge weights to `Integer.MAX_VALUE` directly (overflows to negative—check `dist[u] != INF` first)."]$dsa$::jsonb,
  $dsa${"java":"import java.util.Arrays;\n\nclass Solution {\n    public int findCheapestPrice(int n, int[][] flights, int src, int dst, int k) {\n        final int INF = Integer.MAX_VALUE / 2;\n        int[] dist = new int[n];\n        Arrays.fill(dist, INF);\n        dist[src] = 0;\n\n        for (int step = 0; step <= k; step++) {\n            int[] next = Arrays.copyOf(dist, n);\n            for (int[] flight : flights) {\n                int u = flight[0], v = flight[1], price = flight[2];\n                if (dist[u] != INF && dist[u] + price < next[v]) {\n                    next[v] = dist[u] + price;\n                }\n            }\n            dist = next;\n        }\n        return dist[dst] == INF ? -1 : dist[dst];\n    }\n}"}$dsa$::jsonb,
  'O(K · E) BF / O(V³) FW',
  'O(V + E)',
  31,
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
  'minimum-spanning-trees-prim-kruskal',
  'Minimum Spanning Trees: Prim & Kruskal',
  'Specialized & Advanced',
  'Connect all vertices with minimum total edge cost using Prim''s priority queue or Kruskal''s Union-Find.',
  'To wire isolated islands with the cheapest bridges, Kruskal sorts every possible bridge and skips any that form a loop; Prim grows one connected island outward by always grabbing the cheapest outgoing bridge.',
  'A Minimum Spanning Tree (MST) connects all V vertices of a weighted undirected graph using exactly V - 1 acyclic edges of smallest total weight. Kruskal sorts edges by weight with `Integer.compare` and merges components via Union-Find. Prim grows from vertex 0 using a `PriorityQueue<int[]>` Min Heap and a `boolean[] visited` array.',
  'Minimizes total connection cost for networks, roads, and 2D Manhattan point graphs (such as Min Cost to Connect All Points).',
  $dsa${"title":"Kruskal MST on 3 nodes with edges (0,1,4), (1,2,2), (0,2,3)","input":"V = 3, edges = [(0,1,4), (1,2,2), (0,2,3)]","trace":["Sort edges by weight: (1,2,2), (0,2,3), (0,1,4)","Take (1,2,2): union(1,2) merges -> cost = 2, edgesUsed = 1","Take (0,2,3): union(0,2) merges -> cost = 5, edgesUsed = 2 (== V - 1, stop!)"],"output":"Total MST cost = 5"}$dsa$::jsonb,
  $dsa$["Sparse edge list given explicitly -> Kruskal's (`Arrays.sort` + Union-Find).","Dense or complete graph (e.g., all pairwise distances between 2D points) -> Prim's (`PriorityQueue` or O(V²) array)."]$dsa$::jsonb,
  'mst_bellman',
  $dsa$[{"title":"Sort edges safely for Kruskal","detail":"Use `Arrays.sort(edges, (a, b) -> Integer.compare(a[2], b[2]));` and add weight only when `uf.union(u, v)` returns true."},{"title":"Skip already-visited nodes in Prim","detail":"When polling `{cost, u}` from the Min Heap, `if (visited[u]) continue;` before adding `cost` and pushing unvisited neighbors."}]$dsa$::jsonb,
  $dsa$["Any connected MST on V nodes contains exactly V - 1 edges.","Both algorithms run in O(E log E) / O(E log V) on general graphs; stop early once V nodes / V - 1 edges are connected."]$dsa$::jsonb,
  $dsa$["Marking `visited[v] = true` on `offer` instead of `poll` in Prim's algorithm (can lock in a suboptimal heavy edge).","Using `(a, b) -> a[2] - b[2]` instead of `Integer.compare(a[2], b[2])` when sorting large or negative weights."]$dsa$::jsonb,
  $dsa${"java":"import java.util.ArrayList;\nimport java.util.Arrays;\nimport java.util.List;\nimport java.util.PriorityQueue;\n\nclass Solution {\n    private static class UnionFind {\n        private final int[] parent;\n        UnionFind(int n) {\n            parent = new int[n];\n            for (int i = 0; i < n; i++) parent[i] = i;\n        }\n        int find(int x) {\n            return parent[x] == x ? x : (parent[x] = find(parent[x]));\n        }\n        boolean union(int a, int b) {\n            int ra = find(a), rb = find(b);\n            if (ra == rb) return false;\n            parent[rb] = ra;\n            return true;\n        }\n    }\n\n    public int kruskalMST(int n, int[][] edges) {\n        Arrays.sort(edges, (a, b) -> Integer.compare(a[2], b[2]));\n        UnionFind uf = new UnionFind(n);\n        int total = 0, used = 0;\n        for (int[] e : edges) {\n            if (uf.union(e[0], e[1])) {\n                total += e[2];\n                if (++used == n - 1) break;\n            }\n        }\n        return total;\n    }\n\n    public int primMST(int n, int[][] edges) {\n        List<List<int[]>> adj = new ArrayList<>();\n        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());\n        for (int[] e : edges) {\n            adj.get(e[0]).add(new int[] { e[1], e[2] });\n            adj.get(e[1]).add(new int[] { e[0], e[2] });\n        }\n        boolean[] visited = new boolean[n];\n        PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> Integer.compare(a[0], b[0]));\n        pq.offer(new int[] { 0, 0 }); // {cost, node}\n        int total = 0, seen = 0;\n        while (!pq.isEmpty() && seen < n) {\n            int[] curr = pq.poll();\n            int cost = curr[0], u = curr[1];\n            if (visited[u]) continue;\n            visited[u] = true;\n            total += cost;\n            seen++;\n            for (int[] nxt : adj.get(u)) {\n                if (!visited[nxt[0]]) pq.offer(new int[] { nxt[1], nxt[0] });\n            }\n        }\n        return total;\n    }\n}"}$dsa$::jsonb,
  'O(E log E) Kruskal / O(E log V) Prim',
  'O(V + E)',
  32,
  7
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

update public.questions set order_index = order_index + 10000 where order_index < 10000;

insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Array Allocation', 'Index Offset']::text[],
  true,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  (select id from public.concepts where slug = 'big-o-notation'),
  'fizz-buzz',
  412,
  'Fizz Buzz',
  'easy',
  'https://leetcode.com/problems/fizz-buzz/',
  'Linear Loop & Modulo',
  ARRAY['Conditional Branching', 'String Formatting']::text[],
  true,
  2,
  10,
  'Builds clean single-loop control flow and divisibility checks in exact O(n) time.',
  'Check divisibility by 15 (both 3 and 5) first before checking 3 and 5 separately.',
  'O(n)',
  'O(n)',
  ARRAY['math', 'string', 'simulation']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  (select id from public.concepts where slug = 'big-o-notation'),
  'richest-customer-wealth',
  1672,
  'Richest Customer Wealth',
  'easy',
  'https://leetcode.com/problems/richest-customer-wealth/',
  '2D Matrix Traversal',
  ARRAY['Running Maximum', 'Nested Loop Analysis']::text[],
  true,
  3,
  10,
  'Makes O(m * n) matrix runtime analysis intuitive using rows and columns.',
  'Sum each customer row independently and maintain max_wealth across all rows.',
  'O(m * n)',
  'O(1)',
  ARRAY['array', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Call Stack Tracing', '1D Iterative Transition']::text[],
  true,
  4,
  15,
  'Contrasts O(2^n) naive recursion against O(n) memoized or iterative state—making Big-O tangible immediately.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  (select id from public.concepts where slug = 'recursion-and-call-stack'),
  'power-of-two',
  231,
  'Power of Two',
  'easy',
  'https://leetcode.com/problems/power-of-two/',
  'Logarithmic Recursion',
  ARRAY['Divide by Half', 'Bitwise Check']::text[],
  true,
  5,
  12,
  'Demonstrates O(log n) recursive halving clearly and pairs naturally with bit checks.',
  'Base case: n == 1 is true; if n <= 0 or n % 2 != 0 return false; recurse on n // 2.',
  'O(log n)',
  'O(log n)',
  ARRAY['recursion', 'math', 'bit-manipulation']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'fundamentals'),
  (select id from public.concepts where slug = 'recursion-and-call-stack'),
  'powx-n',
  50,
  'Pow(x, n)',
  'medium',
  'https://leetcode.com/problems/powx-n/',
  'Binary Exponentiation',
  ARRAY['Divide & Conquer Recursion', 'Negative Exponent Handling']::text[],
  false,
  6,
  25,
  'Teaches divide-and-conquer recursion that cuts O(n) repeated multiplication down to O(log n).',
  'Convert negative n via x = 1/x and n = -n, then square half = pow(x, n // 2).',
  'O(log n)',
  'O(log n)',
  ARRAY['recursion', 'math', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['In-Place Accumulation', 'Linear Scan']::text[],
  true,
  7,
  12,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'move-zeroes',
  283,
  'Move Zeroes',
  'easy',
  'https://leetcode.com/problems/move-zeroes/',
  'Same-Direction Write Pointer',
  ARRAY['In-Place Partition', 'Two Pointers']::text[],
  true,
  8,
  15,
  'Essential in-place array Compaction exercise without allocating an extra copy.',
  'Keep a slow write index for non-zero values and swap nums[write] with nums[read] whenever nums[read] != 0.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'remove-duplicates-from-sorted-array',
  26,
  'Remove Duplicates from Sorted Array',
  'easy',
  'https://leetcode.com/problems/remove-duplicates-from-sorted-array/',
  'Sorted In-Place Deduplication',
  ARRAY['Read/Write Pointers', 'Monotonic Scan']::text[],
  true,
  9,
  15,
  'Teaches how sorted neighbors allow O(1)-space in-place filtering via two array indices.',
  'Only write nums[read] into nums[write] when nums[read] differs from nums[write - 1].',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'range-sum-query-immutable',
  303,
  'Range Sum Query - Immutable',
  'easy',
  'https://leetcode.com/problems/range-sum-query-immutable/',
  'Immutable Prefix Sum Array',
  ARRAY['O(1) Range Query', 'Off-by-One Sentinel Zero']::text[],
  true,
  10,
  15,
  'Formalizes prefix[right + 1] - prefix[left] using a 1-padded prefix array.',
  'Prepend a 0 at index 0 of prefix so sumRange(0, right) needs no special case.',
  'O(n) init / O(1) query',
  'O(n)',
  ARRAY['array', 'prefix-sum', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'product-of-array-except-self',
  238,
  'Product of Array Except Self',
  'medium',
  'https://leetcode.com/problems/product-of-array-except-self/',
  'Prefix & Suffix Products',
  ARRAY['Two-Pass Scan', 'O(1) Extra Space']::text[],
  false,
  11,
  25,
  'Generalizes prefix accumulation to left-and-right passes without dividing by zero.',
  'Store prefix products in output[] going left-to-right, then multiply by a running suffix product right-to-left.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'arrays-and-memory'),
  'subarray-sum-equals-k',
  560,
  'Subarray Sum Equals K',
  'medium',
  'https://leetcode.com/problems/subarray-sum-equals-k/',
  'Prefix Sum + Hash Map',
  ARRAY['Negative Number Safe', 'Frequency Counting']::text[],
  false,
  12,
  30,
  'Shows why Sliding Window fails with negative numbers and how prefix frequency maps solve subarray targets.',
  'Seed counts = {0: 1}; at each running prefix p, add counts.get(p - k, 0) to the answer.',
  'O(n)',
  'O(n)',
  ARRAY['array', 'prefix-sum', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'two-pointers-pattern'),
  'squares-of-a-sorted-array',
  977,
  'Squares of a Sorted Array',
  'easy',
  'https://leetcode.com/problems/squares-of-a-sorted-array/',
  'Converging Outer Pointers',
  ARRAY['Sorted Merge from Ends', 'Reverse Fill']::text[],
  true,
  13,
  15,
  'Beginner-friendly proof that squaring sorted negatives puts extremes at left and right ends.',
  'Compare abs(nums[left]) vs abs(nums[right]) and fill the output array backward from n - 1 down to 0.',
  'O(n)',
  'O(n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Monotonic Bounds Elimination', 'O(1) Space']::text[],
  true,
  14,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Duplicate Skipping', 'k-Sum Reduction']::text[],
  false,
  15,
  35,
  'Extends sorted two pointers to triplets while teaching duplicate skipping.',
  'Sort first, fix i (skipping duplicate nums[i]), and scan left = i + 1, right = n - 1.',
  'O(n^2)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Two Pointers', 'Invariant Proof']::text[],
  false,
  16,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Prefix/Suffix Max', 'Monotonic Stack Alternative']::text[],
  false,
  17,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'maximum-average-subarray-i',
  643,
  'Maximum Average Subarray I',
  'easy',
  'https://leetcode.com/problems/maximum-average-subarray-i/',
  'Fixed-Length Sliding Window',
  ARRAY['Running Sum Update', 'Contiguous Subarray']::text[],
  true,
  18,
  15,
  'Purest fixed-size sliding window warm-up: add one element on the right, drop one on the left.',
  'Compute sum of the first k elements, then update window += nums[i] - nums[i - k] from index k onward.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Running Minimum', 'One-Pass Greedy']::text[],
  true,
  19,
  18,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Hash Set Window', 'Shrink While Invalid']::text[],
  false,
  20,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Frequency Array', 'Sliding Window']::text[],
  false,
  21,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'minimum-size-subarray-sum',
  209,
  'Minimum Size Subarray Sum',
  'medium',
  'https://leetcode.com/problems/minimum-size-subarray-sum/',
  'Shrink-to-Minimum Window',
  ARRAY['Positive Numbers Invariant', 'Two Pointers']::text[],
  false,
  22,
  25,
  'Contrasts finding the shortest valid window instead of the longest.',
  'Expand right adding nums[right]; while windowSum >= target, record length and subtract nums[left++].',
  'O(n)',
  'O(1)',
  ARRAY['array', 'sliding-window', 'prefix-sum']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'arrays'),
  (select id from public.concepts where slug = 'sliding-window-pattern'),
  'permutation-in-string',
  567,
  'Permutation in String',
  'medium',
  'https://leetcode.com/problems/permutation-in-string/',
  'Fixed-Window Frequency Match',
  ARRAY['26-Bucket Signature', 'Strings']::text[],
  false,
  23,
  30,
  'Bridges fixed sliding windows and anagram frequency signatures cleanly.',
  'Maintain a window of size len(s1) in s2 and track how many of the 26 letters have matching frequencies.',
  'O(n)',
  'O(1) alphabet',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'reverse-string',
  344,
  'Reverse String',
  'easy',
  'https://leetcode.com/problems/reverse-string/',
  'Opposite-End Swap',
  ARRAY['Two Pointers', 'In-Place Mutation']::text[],
  true,
  24,
  10,
  'Builds muscle memory for opposite-end pointer swapping before tackling palindrome variations.',
  'Start left = 0 and right = len(s) - 1, swap s[left] with s[right], and step both inward.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'first-unique-character-in-a-string',
  387,
  'First Unique Character in a String',
  'easy',
  'https://leetcode.com/problems/first-unique-character-in-a-string/',
  'Two-Pass Frequency Array',
  ARRAY['Hash Map', 'Index Scanning']::text[],
  true,
  25,
  12,
  'Reinforces building a frequency table on pass 1 and preserving original character order on pass 2.',
  'Count every letter first, then return the earliest index i where freq[s[i]] == 1.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['26-Slot Buckets', 'Hash Table']::text[],
  true,
  26,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Character Filtering', 'Case Normalization']::text[],
  true,
  27,
  18,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'longest-common-prefix',
  14,
  'Longest Common Prefix',
  'easy',
  'https://leetcode.com/problems/longest-common-prefix/',
  'Vertical Column Scan',
  ARRAY['Prefix Shrinking', 'Edge-Case Handling']::text[],
  true,
  28,
  15,
  'Practices safe bounds checking across strings of differing lengths.',
  'Compare character i of strs[0] across every string; stop as soon as i reaches any string''s length or chars differ.',
  'O(S) total chars',
  'O(1)',
  ARRAY['string']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'longest-palindrome',
  409,
  'Longest Palindrome',
  'easy',
  'https://leetcode.com/problems/longest-palindrome/',
  'Parity Frequency Counting',
  ARRAY['Greedy', 'Hash Map']::text[],
  false,
  29,
  15,
  'Teaches palindrome combinatorics: pairs count everywhere plus at most one odd center character.',
  'Add (count // 2) * 2 for every character frequency, and add 1 at the end if any character had an odd count.',
  'O(n)',
  'O(1) alphabet',
  ARRAY['string', 'greedy', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Hash Map Grouping', 'Frequency Key']::text[],
  false,
  30,
  25,
  'Turns 26-letter frequency signatures into O(n * k) Hash Map keys to cluster anagram groups.',
  'Convert each word into tuple(26 counts) or sorted string key and append to map[key].',
  'O(n * k)',
  'O(n * k)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'longest-palindromic-substring',
  5,
  'Longest Palindromic Substring',
  'medium',
  'https://leetcode.com/problems/longest-palindromic-substring/',
  'Expand Around Center',
  ARRAY['Odd & Even Centers', 'Two Pointers']::text[],
  false,
  31,
  30,
  'Classic O(1)-space expand-around-center technique replacing quadratic DP tables.',
  'For every index i, expand outward twice: once centered at (i, i) and once at (i, i + 1).',
  'O(n^2)',
  'O(1)',
  ARRAY['string', 'two-pointers', 'dynamic-programming']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'palindromic-substrings',
  647,
  'Palindromic Substrings',
  'medium',
  'https://leetcode.com/problems/palindromic-substrings/',
  'Expand & Count Centers',
  ARRAY['Two Pointers', 'DP Counting']::text[],
  false,
  32,
  25,
  'Reinforces Expand-Around-Center immediately by counting every valid symmetric step.',
  'Each successful expansion step where s[l] == s[r] adds +1 to total palindromic substrings.',
  'O(n^2)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'strings'),
  (select id from public.concepts where slug = 'strings-patterns'),
  'minimum-window-substring',
  76,
  'Minimum Window Substring',
  'hard',
  'https://leetcode.com/problems/minimum-window-substring/',
  'Need/Have Sliding Window',
  ARRAY['Hash Map Frequency', 'Shrink-to-Minimum']::text[],
  false,
  33,
  45,
  'Ultimate string window mastery test balancing need/have counts across two hash tables.',
  'Track formedMatches == requiredUniqueChars so validity checks stay O(1) instead of rescanning the alphabet.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Early Exit', 'Space-Time Tradeoff']::text[],
  true,
  34,
  10,
  'Demonstrates converting O(n^2) pair scans into O(n) with a Hash Set.',
  'Insert elements into a Set one by one; if seen.has(x) is already true, return true.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Single-Pass Lookup', 'Value-to-Index Mapping']::text[],
  true,
  35,
  15,
  'The iconic interview entry problem—trading O(n) space to avoid O(n^2) nested loops.',
  'Before storing nums[i] -> i in the map, check if (target - nums[i]) already exists in it.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'contains-duplicate-ii',
  219,
  'Contains Duplicate II',
  'easy',
  'https://leetcode.com/problems/contains-duplicate-ii/',
  'Bounded-Window Hash Set',
  ARRAY['Index Distance Tracking', 'Sliding Window']::text[],
  true,
  36,
  15,
  'Combines membership lookup with an index distance constraint (|i - j| <= k).',
  'Store last_seen[val] = i in a hash map (or keep a k-sized hash set window).',
  'O(n)',
  'O(min(n, k))',
  ARRAY['array', 'hash-table', 'sliding-window']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'isomorphic-strings',
  205,
  'Isomorphic Strings',
  'easy',
  'https://leetcode.com/problems/isomorphic-strings/',
  'Bijective Two-Way Map',
  ARRAY['Character Mapping', 'Injection Invariant']::text[],
  true,
  37,
  18,
  'Teaches why one-to-one mapping requires two inverse hash maps (not just s -> t).',
  'Check both s_to_t[c1] == c2 and t_to_s[c2] == c1 so two characters never map onto the same target.',
  'O(n)',
  'O(1) charset',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'intersection-of-two-arrays',
  349,
  'Intersection of Two Arrays',
  'easy',
  'https://leetcode.com/problems/intersection-of-two-arrays/',
  'Hash Set Intersection',
  ARRAY['Set Membership', 'Deduplication']::text[],
  true,
  38,
  12,
  'Clean set-intersection fundamental using O(n) lookup and deduplicated output.',
  'Convert the smaller array into a Set, then iterate the other array collecting matches.',
  'O(n + m)',
  'O(min(n, m))',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'word-pattern',
  290,
  'Word Pattern',
  'easy',
  'https://leetcode.com/problems/word-pattern/',
  'Char-to-Word Bijection',
  ARRAY['String Tokenization', 'Dual Hash Maps']::text[],
  false,
  39,
  18,
  'Applies bijective hash mapping from single characters to full space-delimited words.',
  'Split s into words first; verify len(words) == len(pattern) before maintaining dual hash maps.',
  'O(n)',
  'O(n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Min-Heap Alternative', 'Bucket Indexing']::text[],
  false,
  40,
  30,
  'Combines hash frequency counting with bucket arrays to extract top-k elements in linear time.',
  'Invert counts into buckets[freq].push(num) and walk backwards from max frequency.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Sequence Start Pruning', 'Union-Find Alternative']::text[],
  false,
  41,
  30,
  'Classic trick: only start counting when (num - 1) is NOT in the Hash Set for amortized O(n) runtime.',
  'Put all numbers in a Set; for each x where (x - 1) is absent, count consecutive x + 1, x + 2...',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'valid-sudoku',
  36,
  'Valid Sudoku',
  'medium',
  'https://leetcode.com/problems/valid-sudoku/',
  'Composite Grid Hash Sets',
  ARRAY['Box Coordinate Indexing', 'Matrix Traversal']::text[],
  false,
  42,
  25,
  'Practices hashing composite keys for rows, columns, and 3x3 sub-boxes in a single scan.',
  'Map cell (r, c) to box index (r // 3, c // 3) and track seen digits per row, col, and box.',
  'O(1) fixed 9x9',
  'O(1) fixed 9x9',
  ARRAY['array', 'matrix', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'hashing'),
  (select id from public.concepts where slug = 'hash-maps-and-sets'),
  'lru-cache',
  146,
  'LRU Cache',
  'medium',
  'https://leetcode.com/problems/lru-cache/',
  'Hash Map + Doubly Linked List',
  ARRAY['O(1) Eviction', 'System Design Classic']::text[],
  false,
  43,
  40,
  'Signature design problem combining O(1) hash lookup with O(1) linked list recency reordering.',
  'Store key -> list node in a Hash Map; move accessed nodes to head and evict from tail on overflow.',
  'O(1) get & put',
  'O(capacity)',
  ARRAY['hash-table', 'linked-list', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Merge Sort Combine Step', 'In-Place Fill']::text[],
  true,
  44,
  18,
  'Isolates Merge Sort''s merge subroutine in-place by writing backward from index m + n - 1.',
  'Compare the largest remaining items of nums1 and nums2 and place the winner at the back.',
  'O(m + n)',
  'O(1)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'sorting-algorithms'),
  'majority-element',
  169,
  'Majority Element',
  'easy',
  'https://leetcode.com/problems/majority-element/',
  'Order Statistics / Boyer-Moore',
  ARRAY['Median After Sort', 'Hash Map']::text[],
  true,
  45,
  15,
  'Compares O(n log n) middle-index sorting intuition against O(1)-space Boyer-Moore Voting.',
  'After sorting, the strict majority (> n/2) always occupies index n // 2; or track candidate + count in O(n).',
  'O(n)',
  'O(1)',
  ARRAY['array', 'sorting', 'counting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'quicksort-and-basic-sorts'),
  'height-checker',
  1051,
  'Height Checker',
  'easy',
  'https://leetcode.com/problems/height-checker/',
  'Counting Sort Baseline',
  ARRAY['Order Comparison', 'Linear Bucket Sort']::text[],
  true,
  46,
  15,
  'Demonstrates when small integer value ranges (1..100) allow O(n) Counting Sort instead of O(n log n).',
  'Build expected = sorted(heights) (or use a 101-slot frequency array) and count indices where expected[i] != heights[i].',
  'O(n log n) / O(n + k)',
  'O(n)',
  ARRAY['array', 'sorting', 'counting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'quicksort-and-basic-sorts'),
  'sort-colors',
  75,
  'Sort Colors',
  'medium',
  'https://leetcode.com/problems/sort-colors/',
  '3-Way Quicksort Partition',
  ARRAY['Dutch National Flag', 'In-Place Swap']::text[],
  false,
  47,
  25,
  'Master Dutch National Flag partitioning—the exact 3-way partition trick that safeguards Quicksort.',
  'Use low, mid, high pointers. Swap 0s to low++ (mid++), keep 1s at mid++, and swap 2s to high-- without advancing mid.',
  'O(n)',
  'O(1)',
  ARRAY['array', 'sorting', 'two-pointers']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Divide & Conquer', 'Guaranteed O(n log n)']::text[],
  false,
  48,
  30,
  'Verify your O(n log n) Merge Sort implementation from scratch on adversarial test cases.',
  'Naive Quicksort times out on sorted inputs—implement Merge Sort or randomized pivot Quicksort.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'quicksort-and-basic-sorts'),
  'largest-number',
  179,
  'Largest Number',
  'medium',
  'https://leetcode.com/problems/largest-number/',
  'Custom Pairwise Comparator',
  ARRAY['String Concatenation Order', 'Greedy']::text[],
  false,
  49,
  25,
  'Teaches writing non-trivial custom sort comparators comparing string concatenations a+b vs b+a.',
  'Convert ints to strings and sort x before y if (x + y) > (y + x); watch out for all-zero edge cases (''0'').',
  'O(n log n)',
  'O(n)',
  ARRAY['array', 'string', 'sorting', 'greedy']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'sorting'),
  (select id from public.concepts where slug = 'quicksort-and-basic-sorts'),
  'h-index',
  274,
  'H-Index',
  'medium',
  'https://leetcode.com/problems/h-index/',
  'Sorted Threshold Scan',
  ARRAY['Bucket Counting', 'Binary Search Alternative']::text[],
  false,
  50,
  25,
  'Shows both descending sorting and O(n) bucket accumulation for threshold queries.',
  'Sort descending and find the largest count i + 1 where citations[i] >= i + 1.',
  'O(n log n) / O(n)',
  'O(1) / O(n)',
  ARRAY['array', 'sorting', 'counting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Exact Target Search', 'Closed Interval [L, R]']::text[],
  true,
  51,
  12,
  'Zero-distraction implementation of the standard [left, right] binary search loop.',
  'Compute mid = left + (right - left) // 2 and adjust left = mid + 1 or right = mid - 1.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-on-answers'),
  'search-insert-position',
  35,
  'Search Insert Position',
  'easy',
  'https://leetcode.com/problems/search-insert-position/',
  'Lower Bound Insertion',
  ARRAY['Binary Search Boundary', 'Lower Bound']::text[],
  true,
  52,
  15,
  'Introduces lower-bound semantics: returning left when target is not found.',
  'When the standard while (left <= right) loop exits without a match, left is the exact sorted insertion index.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-on-answers'),
  'first-bad-version',
  278,
  'First Bad Version',
  'easy',
  'https://leetcode.com/problems/first-bad-version/',
  'First-True Boundary Search',
  ARRAY['Monotonic Predicate', 'Minimize Calls']::text[],
  true,
  53,
  15,
  'Cleanest entry into FFFTTT predicate boundaries, paving the way for Binary Search on Answers.',
  'When isBadVersion(mid) is true, record mid as candidate and search left half (right = mid).',
  'O(log n)',
  'O(1)',
  ARRAY['binary-search', 'interactive']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-on-answers'),
  'find-first-and-last-position-of-element-in-sorted-array',
  34,
  'Find First and Last Position of Element in Sorted Array',
  'medium',
  'https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/',
  'Left & Right Boundary Search',
  ARRAY['Lower/Upper Bound', 'Duplicate Elements']::text[],
  false,
  54,
  25,
  'Trains lower-bound and upper-bound variations cleanly without off-by-one bugs.',
  'Run two binary searches: when nums[mid] == target, record mid and keep searching left (for start) or right (for end).',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'search-a-2d-matrix',
  74,
  'Search a 2D Matrix',
  'medium',
  'https://leetcode.com/problems/search-a-2d-matrix/',
  'Flattened Matrix Binary Search',
  ARRAY['Index Coordinate Math', 'Binary Search']::text[],
  false,
  55,
  20,
  'Shows how a sorted 2D grid maps directly to 1D binary search via row = mid // cols, col = mid % cols.',
  'Binary search range 0..m*n-1 and read matrix[mid // n][mid % n].',
  'O(log(m * n))',
  'O(1)',
  ARRAY['binary-search', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-pattern'),
  'find-minimum-in-rotated-sorted-array',
  153,
  'Find Minimum in Rotated Sorted Array',
  'medium',
  'https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/',
  'Pivot Minimum Binary Search',
  ARRAY['Half-Sorted Comparison', 'Divide & Conquer']::text[],
  false,
  56,
  25,
  'Distills rotated-array invariants down to comparing nums[mid] against nums[right].',
  'If nums[mid] > nums[right], the inflection point must lie in [mid + 1, right]; otherwise in [left, mid].',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Binary Search', 'Sorted Subrange Check']::text[],
  false,
  57,
  30,
  'Builds decision skill: identify which half is strictly sorted, then test if target lies inside it.',
  'Either [left..mid] is sorted or [mid..right] is sorted. Check if target falls inside the sorted interval.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-on-answers'),
  'koko-eating-bananas',
  875,
  'Koko Eating Bananas',
  'medium',
  'https://leetcode.com/problems/koko-eating-bananas/',
  'Binary Search on Answer Space',
  ARRAY['Monotonic Feasibility Check', 'Greedy Check']::text[],
  false,
  58,
  30,
  'Essential gateway problem for searching a monotonic feasibility predicate over speed/capacity.',
  'Binary search eating speed k in [1, max(piles)] and write a helper checking total hours <= h.',
  'O(n log M)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'binary-search'),
  (select id from public.concepts where slug = 'binary-search-on-answers'),
  'median-of-two-sorted-arrays',
  4,
  'Median of Two Sorted Arrays',
  'hard',
  'https://leetcode.com/problems/median-of-two-sorted-arrays/',
  'Partition Cut Binary Search',
  ARRAY['Order Statistics', 'Divide & Conquer']::text[],
  false,
  59,
  45,
  'Advanced binary search capstone partitioning two sorted arrays simultaneously in O(log(min(m, n))).',
  'Binary search how many elements i to take from the shorter array; j is fixed by halfTotal - i.',
  'O(log(min(m, n)))',
  'O(1)',
  ARRAY['binary-search', 'array', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-list-merging-and-cycles'),
  'middle-of-the-linked-list',
  876,
  'Middle of the Linked List',
  'easy',
  'https://leetcode.com/problems/middle-of-the-linked-list/',
  'Fast & Slow Pointers',
  ARRAY['Single-Pass Midpoint', 'Linked List Traversal']::text[],
  true,
  60,
  12,
  'Simplest fast/slow pointer warm-up before cycle detection or palindrome splitting.',
  'Advance slow by 1 step and fast by 2 steps while fast and fast.next are non-null.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['prev/curr/next Iteration', 'Recursive Reversal']::text[],
  true,
  61,
  15,
  'The core pointer-rewiring primitive reused inside Reorder List and Palindrome Linked List.',
  'Save nxt = curr.next, flip curr.next = prev, advance prev = curr, curr = nxt.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-list-merging-and-cycles'),
  'merge-two-sorted-lists',
  21,
  'Merge Two Sorted Lists',
  'easy',
  'https://leetcode.com/problems/merge-two-sorted-lists/',
  'Dummy Head Stitching',
  ARRAY['Two-List Merge', 'Iterative Pointers']::text[],
  true,
  62,
  18,
  'Shows how a dummy sentinel node eliminates empty-head edge cases completely.',
  'Create dummy = ListNode(); attach the smaller node to tail.next and advance both.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-list-merging-and-cycles'),
  'linked-list-cycle',
  141,
  'Linked List Cycle',
  'easy',
  'https://leetcode.com/problems/linked-list-cycle/',
  'Floyd''s Fast & Slow Pointers',
  ARRAY['Cycle Detection', 'O(1) Space']::text[],
  true,
  63,
  18,
  'Canonical fast/slow tortoise-and-hare loop detector using O(1) memory.',
  'Advance slow by 1 step and fast by 2 steps; if slow === fast, a cycle exists.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'remove-duplicates-from-sorted-list',
  83,
  'Remove Duplicates from Sorted List',
  'easy',
  'https://leetcode.com/problems/remove-duplicates-from-sorted-list/',
  'Next-Pointer Bypass',
  ARRAY['Sorted List Scan', 'Pointer Rewiring']::text[],
  true,
  64,
  12,
  'Practices skipping redundant nodes cleanly without losing head references.',
  'When curr.val == curr.next.val, set curr.next = curr.next.next instead of advancing curr.',
  'O(n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-list-merging-and-cycles'),
  'palindrome-linked-list',
  234,
  'Palindrome Linked List',
  'easy',
  'https://leetcode.com/problems/palindrome-linked-list/',
  'Find Midpoint + Reverse Second Half',
  ARRAY['Fast & Slow Pointers', 'In-Place Comparison']::text[],
  false,
  65,
  22,
  'Synthesizes Middle-of-List + Reverse-List into a clean O(1)-space verification.',
  'Find middle via fast/slow pointers, reverse from slow onward, then compare values from both ends.',
  'O(n)',
  'O(1)',
  ARRAY['linked-list', 'two-pointers', 'stack']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'remove-nth-node-from-end-of-list',
  19,
  'Remove Nth Node From End of List',
  'medium',
  'https://leetcode.com/problems/remove-nth-node-from-end-of-list/',
  'Fixed-Gap Two Pointers',
  ARRAY['Dummy Sentinel Node', 'Single-Pass Deletion']::text[],
  false,
  66,
  25,
  'Teaches fixed n-step pointer spacing paired with a dummy node to safely delete the head.',
  'Advance fast n steps ahead of slow (both starting at dummy), then move together until fast.next is null.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-list-merging-and-cycles'),
  'linked-list-cycle-ii',
  142,
  'Linked List Cycle II',
  'medium',
  'https://leetcode.com/problems/linked-list-cycle-ii/',
  'Floyd Cycle Entry Math',
  ARRAY['Fast & Slow Pointers', 'Phase-2 Head Reset']::text[],
  false,
  67,
  30,
  'Completes Floyd''s algorithm by resetting one pointer to head to pinpoint the exact cycle entry.',
  'After slow and fast collide inside the cycle, reset slow = head and advance both 1 step at a time until they meet.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-list-merging-and-cycles'),
  'reorder-list',
  143,
  'Reorder List',
  'medium',
  'https://leetcode.com/problems/reorder-list/',
  'Midpoint + Reverse + Alternating Merge',
  ARRAY['Fast & Slow Pointers', 'In-Place Stitching']::text[],
  false,
  68,
  35,
  'Combines all 3 linked-list mechanics—splitting, reversing, and weaving—into one clean problem.',
  'Split at midpoint, reverse the second half, and alternate nodes one by one.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'linked-lists'),
  (select id from public.concepts where slug = 'linked-lists-fast-slow'),
  'add-two-numbers',
  2,
  'Add Two Numbers',
  'medium',
  'https://leetcode.com/problems/add-two-numbers/',
  'Carry Propagation List Builder',
  ARRAY['Dummy Head', 'Elementary Arithmetic Simulation']::text[],
  false,
  69,
  25,
  'Reinforces clean dummy-tail construction and handling unequal lengths plus leftover carry.',
  'Loop while l1 or l2 or carry is truthy; append ListNode(total % 10) and update carry = total // 10.',
  'O(max(m, n))',
  'O(max(m, n))',
  ARRAY['linked-list', 'math']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Hash Map Pairs', 'LIFO Validation']::text[],
  true,
  70,
  15,
  'Builds core LIFO nesting intuition by matching closing brackets with the top opener.',
  'Push opening brackets; for any closing bracket verify stack is non-empty and top matches.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'remove-all-adjacent-duplicates-in-string',
  1047,
  'Remove All Adjacent Duplicates In String',
  'easy',
  'https://leetcode.com/problems/remove-all-adjacent-duplicates-in-string/',
  'Chain Reaction Stack',
  ARRAY['String Builder Stack', 'Linear Cancellation']::text[],
  true,
  71,
  15,
  'Illustrates how popping from a stack exposes newly adjacent pairs for cascading removals in O(n).',
  'If stack is non-empty and stack[-1] == ch, pop; otherwise append ch.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'next-greater-element-i',
  496,
  'Next Greater Element I',
  'easy',
  'https://leetcode.com/problems/next-greater-element-i/',
  'Monotonic Decreasing Stack + Hash Map',
  ARRAY['Next Greater Element', 'Precomputed Lookup']::text[],
  true,
  72,
  20,
  'Easiest introduction to Monotonic Decreasing Stacks paired with a Hash Map lookup.',
  'Maintain a monotonic decreasing stack over nums2; whenever x > stack[-1], pop and record next_greater[popped] = x.',
  'O(n + m)',
  'O(n)',
  ARRAY['stack', 'monotonic-stack', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Prefix Minimum Snapshot', 'O(1) Query Design']::text[],
  false,
  73,
  25,
  'Shows how storing (value, minSoFar) pairs preserves O(1) getMin() across arbitrary pops.',
  'Maintain a parallel minStack tracking the minimum up to each depth.',
  'O(1) per operation',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'evaluate-reverse-polish-notation',
  150,
  'Evaluate Reverse Polish Notation',
  'medium',
  'https://leetcode.com/problems/evaluate-reverse-polish-notation/',
  'Expression Operand Stack',
  ARRAY['Postfix Parsing', 'Integer Truncation']::text[],
  false,
  74,
  20,
  'Classic stack application for expression evaluation without parentheses ambiguity.',
  'Push numbers onto an ArrayDeque; on each operator pop right operand b then left operand a, compute (a op b) using Java integer division (truncates toward zero), and push back.',
  'O(n)',
  'O(n)',
  ARRAY['stack', 'array', 'math']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'daily-temperatures',
  739,
  'Daily Temperatures',
  'medium',
  'https://leetcode.com/problems/daily-temperatures/',
  'Monotonic Decreasing Index Stack',
  ARRAY['Next Warmer Day', 'Amortized O(n)']::text[],
  false,
  75,
  30,
  'Canonical Monotonic Stack problem computing next greater index distances in amortized O(n).',
  'Store unresolved day indices in a decreasing temperature stack and pop whenever today is warmer.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'asteroid-collision',
  735,
  'Asteroid Collision',
  'medium',
  'https://leetcode.com/problems/asteroid-collision/',
  'Directional Collision Simulation',
  ARRAY['Stack Invariant', 'State Loop']::text[],
  false,
  76,
  25,
  'Sharpens stack collision edge cases: collisions only happen when top > 0 and current < 0.',
  'Use a while loop popping smaller positive asteroids while stack[-1] > 0 and curr < 0.',
  'O(n)',
  'O(n)',
  ARRAY['stack', 'array', 'simulation']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'stacks'),
  (select id from public.concepts where slug = 'stacks-and-monotonic-stack'),
  'largest-rectangle-in-histogram',
  84,
  'Largest Rectangle in Histogram',
  'hard',
  'https://leetcode.com/problems/largest-rectangle-in-histogram/',
  'Monotonic Increasing Stack',
  ARRAY['Previous/Next Smaller Bounds', 'Sentinel Flush']::text[],
  false,
  77,
  45,
  'Signature Hard monotonic stack problem computing max rectangular area via left/right smaller bars.',
  'Maintain an increasing stack of (startIndex, height); when a shorter bar arrives, pop taller bars and stretch left startIndex forward.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Sliding Time Stream', 'Amortized Eviction']::text[],
  true,
  78,
  15,
  'Beginner-friendly stream expiration queue evicting stale timestamps from the front.',
  'Push t to queue back, then pop from front while front < t - 3000.',
  'O(1) amortized',
  'O(W) window size',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'queues'),
  (select id from public.concepts where slug = 'queues-and-monotonic-deque'),
  'implement-queue-using-stacks',
  232,
  'Implement Queue using Stacks',
  'easy',
  'https://leetcode.com/problems/implement-queue-using-stacks/',
  'Amortized Two-Stack Queue',
  ARRAY['Lazy Transfer', 'Data Structure Simulation']::text[],
  true,
  79,
  18,
  'Teaches amortized O(1) lazy pouring between an input stack and output stack.',
  'Only pour inStack into outStack when outStack becomes empty; each element moves at most once.',
  'O(1) amortized',
  'O(n)',
  ARRAY['stack', 'queue', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'queues'),
  (select id from public.concepts where slug = 'queues-and-monotonic-deque'),
  'implement-stack-using-queues',
  225,
  'Implement Stack using Queues',
  'easy',
  'https://leetcode.com/problems/implement-stack-using-queues/',
  'Single-Queue Rotation',
  ARRAY['FIFO Reversal', 'Data Structure Design']::text[],
  true,
  80,
  15,
  'Reinforces FIFO queue rotation: pushing x then cycling prior elements behind it exposes LIFO order.',
  'Enqueue x, then rotate the previous len(q) - 1 elements from front to back.',
  'O(n) push / O(1) pop',
  'O(n)',
  ARRAY['queue', 'stack', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'queues'),
  (select id from public.concepts where slug = 'queues-and-monotonic-deque'),
  'design-circular-queue',
  622,
  'Design Circular Queue',
  'medium',
  'https://leetcode.com/problems/design-circular-queue/',
  'Ring Buffer Arithmetic',
  ARRAY['Modulo Wraparound', 'Fixed-Capacity Array']::text[],
  false,
  81,
  25,
  'Clarifies modular index wraparound ((head + count - 1) % k) inside ring buffers.',
  'Store head index and size counter inside a fixed-capacity array so full vs empty checks stay trivial.',
  'O(1) per operation',
  'O(k)',
  ARRAY['queue', 'array', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'queues'),
  (select id from public.concepts where slug = 'queues-and-monotonic-deque'),
  'dota2-senate',
  649,
  'Dota2 Senate',
  'medium',
  'https://leetcode.com/problems/dota2-senate/',
  'Dual Round-Robin Queues',
  ARRAY['Greedy Simulation', 'Queue Indexing']::text[],
  false,
  82,
  25,
  'Demonstrates round-by-round greedy scheduling using two parallel FIFO index queues.',
  'Store R and D indices in separate queues; whichever front index is smaller wins the duel and re-enqueues at index + n.',
  'O(n)',
  'O(n)',
  ARRAY['queue', 'greedy', 'string']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Sliding Window', 'Front Expiration']::text[],
  false,
  83,
  40,
  'Landmark Hard problem showcasing O(1)-amortized double-ended monotonic deques.',
  'Store indices in a deque; drop expired indices from front and smaller values from back before pushing i.',
  'O(n)',
  'O(k)',
  ARRAY['queue', 'deque', 'monotonic-queue', 'sliding-window']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'sum-of-all-subset-xor-totals',
  1863,
  'Sum of All Subset XOR Totals',
  'easy',
  'https://leetcode.com/problems/sum-of-all-subset-xor-totals/',
  'Binary Pick / Skip Decision Tree',
  ARRAY['Bitwise XOR', 'Subset Recursion']::text[],
  true,
  84,
  15,
  'Gentle Easy entry into include/exclude recursion without array copying.',
  'At index i with running xorTotal, return dfs(i + 1, xorTotal ^ nums[i]) + dfs(i + 1, xorTotal).',
  'O(2^n)',
  'O(n)',
  ARRAY['backtracking', 'bit-manipulation', 'array']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Power Set Backtracking', 'Snapshot Copy']::text[],
  true,
  85,
  25,
  'Purest choose / explore / undo-choice template creating all 2^n subsets cleanly.',
  'Either branch pick vs skip at index i, and push path.slice() when i === nums.length.',
  'O(n * 2^n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-permutations-and-combinations'),
  'combinations',
  77,
  'Combinations',
  'medium',
  'https://leetcode.com/problems/combinations/',
  'Bounded-Size Choose Loop',
  ARRAY['Start Index Pruning', 'Backtracking']::text[],
  true,
  86,
  22,
  'Focuses specifically on fixed-size k combinations and pruning unreachable tail loops.',
  'Loop candidate num from start up to n; stop early if remaining candidates cannot fill k - len(path).',
  'O(k * C(n, k))',
  'O(k)',
  ARRAY['backtracking']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-permutations-and-combinations'),
  'combination-sum',
  39,
  'Combination Sum',
  'medium',
  'https://leetcode.com/problems/combination-sum/',
  'Unbounded Candidate Search',
  ARRAY['Start-Index Dedup', 'Target Pruning']::text[],
  false,
  87,
  30,
  'Teaches controlling duplicates via a non-decreasing index while allowing repeated element picks.',
  'Recurse with index i (reuse allowed) on pick, and i + 1 (skip) when moving forward; stop if remaining < 0.',
  'O(2^t)',
  'O(target)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-permutations-and-combinations'),
  'permutations',
  46,
  'Permutations',
  'medium',
  'https://leetcode.com/problems/permutations/',
  'Used-Tracking Permutations',
  ARRAY['Order-Sensitive Search', 'Swapping Alternative']::text[],
  false,
  88,
  25,
  'Contrasts order-sensitive permutations (used[] state) against order-invariant combinations (start index).',
  'Loop all nums on every call; skip indices marked in used[], pick, recurse, then unmark used[i] = false.',
  'O(n * n!)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'subsets-ii',
  90,
  'Subsets II',
  'medium',
  'https://leetcode.com/problems/subsets-ii/',
  'Sort + Same-Depth Skip Dedup',
  ARRAY['Duplicate Pruning', 'Backtracking']::text[],
  false,
  89,
  25,
  'Solves the classic duplicate-input trap by skipping identical values at the same recursion depth.',
  'Sort nums first; inside loop i >= start, skip when i > start and nums[i] == nums[i - 1].',
  'O(n * 2^n)',
  'O(n)',
  ARRAY['backtracking', 'array', 'sorting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'word-search',
  79,
  'Word Search',
  'medium',
  'https://leetcode.com/problems/word-search/',
  '2D Grid DFS Backtracking',
  ARRAY['In-Place Visited Marking', '4-Directional Search']::text[],
  false,
  90,
  30,
  'Bridges linear backtracking trees onto 2D character matrices with clean visited unmarking.',
  'Temporarily overwrite board[r][c] = ''#'' before exploring 4 neighbors, then restore original char on return.',
  'O(M * N * 3^L)',
  'O(L)',
  ARRAY['backtracking', 'matrix', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'recursion-backtracking'),
  (select id from public.concepts where slug = 'backtracking-decision-trees'),
  'n-queens',
  51,
  'N-Queens',
  'hard',
  'https://leetcode.com/problems/n-queens/',
  'Row-by-Row Constraint Backtracking',
  ARRAY['Diagonal Set Pruning', 'Combinatorial Search']::text[],
  false,
  91,
  45,
  'Iconic backtracking benchmark using O(1) column and diagonal conflict sets (r - c and r + c).',
  'Place one queen per row; reject column c immediately if c in cols, (r - c) in diag1, or (r + c) in diag2.',
  'O(N!)',
  'O(N)',
  ARRAY['backtracking', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Post-Order DFS', 'Level-Order BFS Option']::text[],
  true,
  92,
  15,
  'Teaches the simplest post-order tree recurrence returning 1 + max(left, right).',
  'Empty node has height 0; otherwise 1 + max(maxDepth(left), maxDepth(right)).',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Pre-Order Swap', 'DFS / BFS']::text[],
  true,
  93,
  15,
  'Demonstrates pure structural recursion by swapping left/right children on every subtree.',
  'If node is null return null; swap left and right recursively.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'same-tree',
  100,
  'Same Tree',
  'easy',
  'https://leetcode.com/problems/same-tree/',
  'Simultaneous Two-Tree DFS',
  ARRAY['Base Case Null Matching', 'Structural Equality']::text[],
  true,
  94,
  15,
  'Practices dual-pointer recursion across two binary trees simultaneously.',
  'If both are null return true; if only one is null or p.val != q.val return false; recurse left & right.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'symmetric-tree',
  101,
  'Symmetric Tree',
  'easy',
  'https://leetcode.com/problems/symmetric-tree/',
  'Mirror Two-Subtree DFS',
  ARRAY['Pre-Order Reflection', 'Queue Mirror Check']::text[],
  true,
  95,
  18,
  'Adapts Same Tree into mirrored checking: compare left.left with right.right and left.right with right.left.',
  'Helper isMirror(t1, t2) checks t1.val == t2.val and isMirror(t1.left, t2.right) and isMirror(t1.right, t2.left).',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Bottom-Up State Return', 'Path Through Node']::text[],
  true,
  96,
  25,
  'Crucial mindset shift: compute subtree height while updating longest path (L + R) across nodes in one pass.',
  'Return height upward to parent, while maximizing global diameter = max(diameter, leftH + rightH).',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'subtree-of-another-tree',
  572,
  'Subtree of Another Tree',
  'easy',
  'https://leetcode.com/problems/subtree-of-another-tree/',
  'Root Scan + SameTree Helper',
  ARRAY['Nested DFS Decomposition', 'Binary Tree']::text[],
  false,
  97,
  22,
  'Reinforces decomposing complex tree questions cleanly using isSameTree(root, subRoot) as a building block.',
  'At each node of root, return true if isSameTree(node, subRoot) or check node.left / node.right recursively.',
  'O(n * m)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Snapshot Level Size', 'Breadth-First Traversal']::text[],
  false,
  98,
  25,
  'Snapshot queue.length per depth level—the exact pattern used for BFS shortest paths.',
  'At the start of each level, loop levelSize = len(queue) times before advancing to the next depth.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'binary-tree-right-side-view',
  199,
  'Binary Tree Right Side View',
  'medium',
  'https://leetcode.com/problems/binary-tree-right-side-view/',
  'BFS Last-of-Level Filter',
  ARRAY['Right-First Pre-Order Option', 'Tree Traversal']::text[],
  false,
  99,
  22,
  'Applies level-order BFS directly by capturing the final node processed on every depth row.',
  'Run level-order traversal; when i == levelSize - 1, append node.val to the result.',
  'O(n)',
  'O(n)',
  ARRAY['tree', 'bfs', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'lowest-common-ancestor-of-a-binary-tree',
  236,
  'Lowest Common Ancestor of a Binary Tree',
  'medium',
  'https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/',
  'Post-Order Signal Bubbling',
  ARRAY['Binary Tree DFS', 'LCA']::text[],
  false,
  100,
  30,
  'Upgrade from BST LCA to general Binary Trees where post-order children signals locate split points.',
  'If root is null, p, or q, return root; if both left and right calls return non-null, root is the split LCA.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'binary-tree-maximum-path-sum',
  124,
  'Binary Tree Maximum Path Sum',
  'hard',
  'https://leetcode.com/problems/binary-tree-maximum-path-sum/',
  'Post-Order Gain + Global Best',
  ARRAY['Binary Tree DFS', 'Negative Subtree Clamping']::text[],
  false,
  101,
  45,
  'Natural Hard step up from Diameter of Binary Tree: clamp negative child gains to 0 while tracking the best split path.',
  'Compute leftGain = Math.max(0, dfs(node.left)) and rightGain = Math.max(0, dfs(node.right)); update best with node.val + leftGain + rightGain, and return node.val + Math.max(leftGain, rightGain).',
  'O(n)',
  'O(h)',
  ARRAY['tree', 'dfs', 'dynamic-programming']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-trees-dfs-bfs'),
  'serialize-and-deserialize-binary-tree',
  297,
  'Serialize and Deserialize Binary Tree',
  'hard',
  'https://leetcode.com/problems/serialize-and-deserialize-binary-tree/',
  'Pre-Order Encoding & Cursor Rebuild',
  ARRAY['Tree Traversal', 'Design', 'Null Markers']::text[],
  false,
  102,
  45,
  'Tests full mastery of tree traversals by encoding explicit null markers to reconstruct the exact binary tree losslessly.',
  'Use pre-order DFS appending ''#'' for null nodes into a StringBuilder; deserialize by advancing a single shared index across the split token array.',
  'O(n)',
  'O(n)',
  ARRAY['tree', 'dfs', 'bfs', 'design']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'search-in-a-binary-search-tree',
  700,
  'Search in a Binary Search Tree',
  'easy',
  'https://leetcode.com/problems/search-in-a-binary-search-tree/',
  'BST Ordering Elimination',
  ARRAY['Tree Binary Search', 'Iterative Path']::text[],
  true,
  103,
  12,
  'Warm-up introducing O(h) BST branch pruning without visiting the opposite subtree.',
  'While root and root.val != val, follow root.left if val < root.val else root.right.',
  'O(h)',
  'O(1) iterative',
  ARRAY['bst', 'tree']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'trees'),
  (select id from public.concepts where slug = 'binary-search-trees'),
  'convert-sorted-array-to-binary-search-tree',
  108,
  'Convert Sorted Array to Binary Search Tree',
  'easy',
  'https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/',
  'Midpoint Divide & Conquer Tree Build',
  ARRAY['Balanced BST', 'Sorted Array']::text[],
  true,
  104,
  18,
  'Builds height-balanced BST intuition: pick mid as root, build left [l..mid-1], build right [mid+1..r].',
  'Base case l > r returns null; middle element splits remaining sorted halves evenly.',
  'O(n)',
  'O(log n)',
  ARRAY['bst', 'tree', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['BST Invariant', 'Strict Inequality']::text[],
  false,
  105,
  25,
  'Fixes the classic mistake of checking only immediate child nodes instead of (min, max) ancestor bounds.',
  'Pass strict (low, high) limits down each call: left narrows high = node.val; right narrows low = node.val.',
  'O(n)',
  'O(h)',
  ARRAY['bst', 'tree', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Ordering Pruning', 'O(1) Space Path']::text[],
  false,
  106,
  20,
  'Exploits BST ordering cleanly in O(h) time and O(1) iterative space.',
  'If both p and q are smaller than node, walk left; if both larger, walk right; otherwise node splits them.',
  'O(h)',
  'O(1)',
  ARRAY['bst', 'tree']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Iterative Stack Early-Exit', 'Sorted Property']::text[],
  false,
  107,
  25,
  'Reinforces that BST in-order traversal yields sorted order—stop cleanly on visit k.',
  'Use an iterative stack to descend left, pop, decrement k, and stop immediately when k == 0.',
  'O(h + k)',
  'O(h)',
  ARRAY['bst', 'tree', 'stack']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Streaming Eviction', 'Priority Queue']::text[],
  true,
  108,
  20,
  'Builds core Top-K intuition: keep a Min Heap of size k so the kth largest sits right on top.',
  'Always pop while heap.size > k; heap[0] is your kth largest answer.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'last-stone-weight',
  1046,
  'Last Stone Weight',
  'easy',
  'https://leetcode.com/problems/last-stone-weight/',
  'Max-Heap Repeated Extraction',
  ARRAY['Max-Heap (PriorityQueue)', 'Simulation']::text[],
  true,
  109,
  15,
  'Cleanly teaches simulating a Max Heap in Java using PriorityQueue with Collections.reverseOrder().',
  'Push weights into new PriorityQueue<>(Collections.reverseOrder()), poll two heaviest stones y and x, and offer (y - x) back if unequal.',
  'O(n log n)',
  'O(n)',
  ARRAY['heap', 'array', 'simulation']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Size-K Min Heap', 'Quickselect Option']::text[],
  false,
  110,
  25,
  'Standard benchmark comparing O(n log k) Min Heap vs sorting and Quickselect.',
  'Push each value into a Min Heap and pop whenever size exceeds k.',
  'O(n log k)',
  'O(k)',
  ARRAY['heap', 'sorting', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'k-closest-points-to-origin',
  973,
  'K Closest Points to Origin',
  'medium',
  'https://leetcode.com/problems/k-closest-points-to-origin/',
  'Max-Heap Size-K Bounding',
  ARRAY['Squared Distance Key', 'Geometry']::text[],
  false,
  111,
  22,
  'Teaches reversing heap polarity: finding K smallest items efficiently using a size-k Max Heap.',
  'Sort/heap by x^2 + y^2 without square root; maintain max-heap of size k popping largest distance.',
  'O(n log k)',
  'O(k)',
  ARRAY['heap', 'sorting', 'geometry']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'task-scheduler',
  621,
  'Task Scheduler',
  'medium',
  'https://leetcode.com/problems/task-scheduler/',
  'Max Heap + Cooldown Queue',
  ARRAY['Greedy Scheduling', 'Frequency Counting']::text[],
  false,
  112,
  35,
  'Pairs a frequency Max Heap with a FIFO cooldown queue to schedule repeated tasks greedily.',
  'Always execute the highest-remaining-frequency ready task and enqueue it into a cooldown queue with readyTime = time + n.',
  'O(totalTime)',
  'O(1) 26 tasks',
  ARRAY['heap', 'greedy', 'queue']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Linked List', 'Divide & Conquer Option']::text[],
  false,
  113,
  40,
  'Canonical Hard milestone pushing active list heads into a size-k Min Heap in O(N log k).',
  'Seed a Min Heap with (head.val, i, head); pop smallest, link it, and push its .next if non-null.',
  'O(N log k)',
  'O(k)',
  ARRAY['heap', 'linked-list', 'divide-and-conquer']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'heaps'),
  (select id from public.concepts where slug = 'heaps-and-priority-queues'),
  'find-median-from-data-stream',
  295,
  'Find Median from Data Stream',
  'hard',
  'https://leetcode.com/problems/find-median-from-data-stream/',
  'Two-Heap Balancing (Max + Min)',
  ARRAY['Streaming Quantiles', 'Design']::text[],
  false,
  114,
  40,
  'Master two balanced heaps (lower-half max heap, upper-half min heap) for O(log n) median updates.',
  'Keep small (max heap) and large (min heap) sizes balanced within 1 and ensure max(small) <= min(large).',
  'O(log n) add / O(1) find',
  'O(n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'find-if-path-exists-in-graph',
  1971,
  'Find if Path Exists in Graph',
  'easy',
  'https://leetcode.com/problems/find-if-path-exists-in-graph/',
  'Adjacency List Reachability',
  ARRAY['Graph BFS / DFS', 'DSU Alternative']::text[],
  true,
  115,
  15,
  'Simplest warm-up to build an undirected adjacency list and verify path reachability with a visited set.',
  'Build List<List<Integer>> graph for both edge directions, then run BFS/DFS from source tracking a boolean[] visited array.',
  'O(V + E)',
  'O(V + E)',
  ARRAY['graph', 'bfs', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'flood-fill',
  733,
  'Flood Fill',
  'easy',
  'https://leetcode.com/problems/flood-fill/',
  '2D Grid Flood Traversal',
  ARRAY['4-Directional DFS/BFS', 'Color Match Pruning']::text[],
  true,
  116,
  15,
  'Gentle grid-graph warm-up introducing 4-directional neighbor bounds and infinite-loop guarding.',
  'If image[sr][sc] already equals color, return immediately; otherwise recolor matching cells via 4 directions.',
  'O(R * C)',
  'O(R * C)',
  ARRAY['graph', 'dfs', 'bfs', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Graph DFS / BFS', 'In-Place Sink Marking']::text[],
  true,
  117,
  25,
  'The quintessential implicit grid-graph flood fill problem for counting connected components.',
  'Each time you see ''1'', increment islands and sink its connected ''1''s with DFS/BFS.',
  'O(R * C)',
  'O(R * C)',
  ARRAY['graph', 'dfs', 'bfs', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'graphs-bfs-dfs'),
  'max-area-of-island',
  695,
  'Max Area of Island',
  'medium',
  'https://leetcode.com/problems/max-area-of-island/',
  'Component Area Aggregation',
  ARRAY['Grid DFS', 'Running Maximum']::text[],
  false,
  118,
  20,
  'Extends Number of Islands by summing recursive subtree counts (1 + up + down + left + right).',
  'Return 0 out-of-bounds or on 0; otherwise sink cell to 0 and return 1 + sum of 4 recursive neighbors.',
  'O(R * C)',
  'O(R * C)',
  ARRAY['graph', 'dfs', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Hash Map Visited', 'DFS / BFS']::text[],
  false,
  119,
  30,
  'Demonstrates mapping original -> cloned nodes before recursing so cycles never infinite-loop.',
  'If node in clones return clones[node]; else create clones[node] first, then clone its neighbors.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Level-by-Level Simultaneous Spread', 'Grid Graph']::text[],
  false,
  120,
  30,
  'Shows why simultaneous propagation seeds ALL starting sources into the BFS queue before stepping.',
  'Push all initial rotten oranges (value 2) at t = 0 and track freshCount decrementing per level.',
  'O(R * C)',
  'O(R * C)',
  ARRAY['graph', 'bfs', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Wildcard Pattern Buckets', 'Shortest Unweighted Path']::text[],
  false,
  121,
  45,
  'Classic Hard BFS treating valid 1-letter transformations as implicit unweighted graph edges.',
  'Group words by wildcard masks like ''h*t'' or try a..z per character position to locate BFS neighbors quickly.',
  'O(N * L^2)',
  'O(N * L^2)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'topological-sort-and-union-find'),
  'find-the-town-judge',
  997,
  'Find the Town Judge',
  'easy',
  'https://leetcode.com/problems/find-the-town-judge/',
  'Directed In/Out-Degree Counting',
  ARRAY['Directed Graph Fundamentals', 'Single-Array Score']::text[],
  true,
  122,
  15,
  'Builds directed-graph in-degree and out-degree fluency essential for Kahn''s Topological Sort.',
  'Track net balance[x] = in_degree - out_degree; only a judge reaches balance == n - 1.',
  'O(V + E)',
  'O(V)',
  ARRAY['graph', 'array']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Directed Cycle Detection', 'BFS In-Degree Queue']::text[],
  true,
  123,
  35,
  'Gold-standard directed dependency cycle problem solved cleanly via in-degree topological peeling.',
  'Enqueue nodes with inDegree == 0; each popped edge reduces neighbor in-degree until all or none remain.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'topological-sort-and-union-find'),
  'course-schedule-ii',
  210,
  'Course Schedule II',
  'medium',
  'https://leetcode.com/problems/course-schedule-ii/',
  'Explicit Topological Ordering',
  ARRAY['Kahn''s Algorithm', 'Directed Acyclic Graph']::text[],
  false,
  124,
  30,
  'Extends Course Schedule from cycle checking to emitting the valid prerequisite study order.',
  'Append each popped node from Kahn''s BFS to order[]; return order if len(order) == numCourses else [].',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Min Heap Priority Queue', 'Weighted Directed Graph']::text[],
  false,
  125,
  35,
  'Teaches weighted positive-edge Dijkstra using a Min Heap and lazy stale-entry skipping.',
  'Pop (dist, u) from Min Heap, skip if u already finalized, relax (dist + w, v) neighbors.',
  'O(E log V)',
  'O(V + E)',
  ARRAY['graph', 'shortest-path', 'heap']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'graphs'),
  (select id from public.concepts where slug = 'topological-sort-and-union-find'),
  'path-with-minimum-effort',
  1631,
  'Path With Minimum Effort',
  'medium',
  'https://leetcode.com/problems/path-with-minimum-effort/',
  'Minimax Grid Dijkstra',
  ARRAY['Priority Queue', 'Binary Search + BFS Alternative']::text[],
  false,
  126,
  35,
  'Adapts Dijkstra cleanly to minimize the maximum edge difference along a 2D grid path.',
  'Minimize path effort = max(currentEffort, abs(height[r][c] - height[nr][nc])) in a Min Heap.',
  'O(R * C log(R * C))',
  'O(R * C)',
  ARRAY['graph', 'shortest-path', 'heap', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Path Compression', 'Adjacency Matrix']::text[],
  true,
  127,
  25,
  'Cleanest entry problem to count connected components with DSU path compression.',
  'Start with components = n and decrement components whenever union(i, j) merges two different roots.',
  'O(n^2 * alpha(n))',
  'O(n)',
  ARRAY['union-find', 'graph', 'dfs']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Incremental Edge Processing', 'Union-Find']::text[],
  true,
  128,
  25,
  'Proves DSU''s incremental cycle detection: the edge joining two same-root vertices creates the cycle.',
  'Iterate edges [u, v] in order; if find(u) == find(v), return [u, v] immediately.',
  'O(n * alpha(n))',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  (select id from public.concepts where slug = 'disjoint-set-union'),
  'accounts-merge',
  721,
  'Accounts Merge',
  'medium',
  'https://leetcode.com/problems/accounts-merge/',
  'Entity Grouping via Shared Key DSU',
  ARRAY['Hash Map + Union-Find', 'Sorted Output Grouping']::text[],
  false,
  129,
  35,
  'Applies DSU to real-world record deduplication by unioning account indices sharing common emails.',
  'Map each email to the first account index owning it; if seen before, union(prevAccountIdx, curAccountIdx).',
  'O(N log N)',
  'O(N)',
  ARRAY['union-find', 'hash-table', 'string']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  (select id from public.concepts where slug = 'disjoint-set-union'),
  'number-of-operations-to-make-network-connected',
  1319,
  'Number of Operations to Make Network Connected',
  'medium',
  'https://leetcode.com/problems/number-of-operations-to-make-network-connected/',
  'Component Count & Edge Budget DSU',
  ARRAY['Spanning Forest Property', 'Union-Find']::text[],
  false,
  130,
  25,
  'Combines spanning-tree edge budgeting (len(connections) >= n - 1) with DSU component counting.',
  'If fewer than n - 1 cables exist return -1; otherwise you need (components - 1) cable moves.',
  'O(n + m * alpha(n))',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'disjoint-set-union'),
  (select id from public.concepts where slug = 'disjoint-set-union'),
  'smallest-string-with-swaps',
  1202,
  'Smallest String With Swaps',
  'medium',
  'https://leetcode.com/problems/smallest-string-with-swaps/',
  'Connected Component Lex Sort (DSU)',
  ARRAY['Group Indices & Sort Characters', 'Union-Find']::text[],
  false,
  131,
  35,
  'Demonstrates transitive equivalence: any characters in the same DSU component can be sorted independently.',
  'Union index pairs, group indices and chars by root parent, sort both, and assign back into output array.',
  'O(n log n)',
  'O(n)',
  ARRAY['union-find', 'string', 'sorting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'assign-cookies',
  455,
  'Assign Cookies',
  'easy',
  'https://leetcode.com/problems/assign-cookies/',
  'Sorted Greedy Matching',
  ARRAY['Sorting', 'Two Pointers']::text[],
  true,
  132,
  15,
  'Crisp introduction to greedy exchange arguments: satisfy the least greedy child with the smallest valid cookie.',
  'Sort greed factors g and cookie sizes s; advance child pointer i only when s[j] >= g[i].',
  'O(n log n + m log m)',
  'O(1)',
  ARRAY['greedy', 'sorting', 'two-pointers']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'lemonade-change',
  860,
  'Lemonade Change',
  'easy',
  'https://leetcode.com/problems/lemonade-change/',
  'Denomination Priority Greedy',
  ARRAY['Local Choice Flexibility', 'Simulation']::text[],
  true,
  133,
  15,
  'Shows why spending larger denominations ($10 + $5 before 3x$5) preserves future flexibility.',
  'Track fives and tens; for a $20 bill prefer giving one $10 and one $5 before falling back to three $5s.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['1D Dynamic Programming View', 'Linear Prefix Reset']::text[],
  true,
  134,
  25,
  'Kadane''s algorithm drops negative running subarrays immediately—a timeless O(n) foundation.',
  'At each x: curSum = max(x, curSum + x), then best = max(best, curSum).',
  'O(n)',
  'O(1)',
  ARRAY['greedy', 'dynamic-programming', 'array']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Linear Horizon Tracking', 'Greedy']::text[],
  false,
  135,
  20,
  'Replaces quadratic DP with tracking a single furthest reachable index left-to-right.',
  'If index i > maxReach return false; update maxReach = max(maxReach, i + nums[i]).',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'jump-game-ii',
  45,
  'Jump Game II',
  'medium',
  'https://leetcode.com/problems/jump-game-ii/',
  'Implicit BFS Window Jumps',
  ARRAY['Greedy Level Expansion', 'Two Pointers']::text[],
  false,
  136,
  25,
  'Advances minimum-jump levels cleanly using currentEnd and farthest horizon pointers.',
  'Iterate up to n - 2; whenever i == currentEnd, increment jumps and set currentEnd = farthest.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Sort by Start Time', 'Greedy Sweep']::text[],
  false,
  137,
  25,
  'Fundamental interval sorting pattern: sort by start time and merge overlapping tails.',
  'If current[0] <= merged[-1][1], extend merged[-1][1] = max(merged[-1][1], current[1]).',
  'O(n log n)',
  'O(n)',
  ARRAY['greedy', 'sorting', 'intervals']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Greedy Exchange Proof', 'Sorting']::text[],
  false,
  138,
  30,
  'Classic greedy proof showing why keeping the earliest-finishing interval minimizes removals.',
  'Sort intervals by end time; if nextStart < prevEnd increment removals while keeping the earlier end.',
  'O(n log n)',
  'O(1) extra',
  ARRAY['greedy', 'sorting', 'intervals']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'greedy-algorithms'),
  (select id from public.concepts where slug = 'greedy-algorithms'),
  'gas-station',
  134,
  'Gas Station',
  'medium',
  'https://leetcode.com/problems/gas-station/',
  'Reset-on-Deficit Circular Greedy',
  ARRAY['Circular Array Proof', 'Running Balance']::text[],
  false,
  139,
  30,
  'Sharpens circular greedy reasoning: if starting at A stalls at B, no station in [A..B] can reach past B.',
  'Verify sum(gas) >= sum(cost); reset tank = 0 and start = i + 1 whenever tank dips negative.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['State Compression O(1)', 'Fibonacci Transition']::text[],
  true,
  140,
  15,
  'Entryway into overlapping subproblems, transitioning naturally from memoization to O(1)-space tabulation.',
  'dp[i] = dp[i - 1] + dp[i - 2], starting from dp[1] = 1, dp[2] = 2.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'min-cost-climbing-stairs',
  746,
  'Min Cost Climbing Stairs',
  'easy',
  'https://leetcode.com/problems/min-cost-climbing-stairs/',
  '1D Optimization DP',
  ARRAY['Cost Minimization', 'Space Compression']::text[],
  true,
  141,
  18,
  'Bridges counting ways (Climbing Stairs) to cost minimization transitions: dp[i] = cost[i] + min(...).',
  'Compute minCost[i] to reach step i from either i - 1 or i - 2; answer is min(dp[n - 1], dp[n - 2]).',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'pascals-triangle',
  118,
  'Pascal''s Triangle',
  'easy',
  'https://leetcode.com/problems/pascals-triangle/',
  '2D Row-by-Row Tabulation',
  ARRAY['Triangular Recurrence', 'Combinatorics']::text[],
  true,
  142,
  15,
  'Makes 2D bottom-up table construction concrete before grid-path DP.',
  'Each inner entry row[j] equals prevRow[j - 1] + prevRow[j], bounded by 1s at both ends.',
  'O(numRows^2)',
  'O(numRows^2)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Rolling Two-Variable State', 'Non-Adjacent Selection']::text[],
  false,
  143,
  25,
  'Establishes the quintessential non-adjacent DP state: dp[i] = max(skip: dp[i-1], rob: nums[i] + dp[i-2]).',
  'Compress space into two running variables prev2 and prev1 updated each house.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'house-robber-ii',
  213,
  'House Robber II',
  'medium',
  'https://leetcode.com/problems/house-robber-ii/',
  'Circular Range Decomposition DP',
  ARRAY['Reuse 1D DP Helper', 'Boundary Splitting']::text[],
  false,
  144,
  25,
  'Teaches breaking circular constraints into two independent linear DP runs.',
  'Return max(nums[0], robLinear(nums[:-1]), robLinear(nums[1:])) so first and last are never chosen together.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'unique-paths',
  62,
  'Unique Paths',
  'medium',
  'https://leetcode.com/problems/unique-paths/',
  '2D Grid Counting DP',
  ARRAY['1D Row Compression', 'Top-Down Transitions']::text[],
  false,
  145,
  22,
  'Foundational 2D grid recurrence summing top and left ways across cells.',
  'Row 0 and Col 0 each have value 1; dp[r][c] = dp[r - 1][c] + dp[r][c - 1].',
  'O(m * n)',
  'O(n)',
  ARRAY['dynamic-programming', 'matrix', 'math']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'minimum-path-sum',
  64,
  'Minimum Path Sum',
  'medium',
  'https://leetcode.com/problems/minimum-path-sum/',
  '2D Grid Min-Cost DP',
  ARRAY['Rolling Row Optimization', 'Matrix Paths']::text[],
  false,
  146,
  25,
  'Applies 2D counting into 2D weighted path optimization step-by-step.',
  'dp[r][c] = grid[r][c] + min(dp[r - 1][c], dp[r][c - 1]) with boundary initialization.',
  'O(m * n)',
  'O(n)',
  ARRAY['dynamic-programming', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Bottom-Up Minimization', 'BFS Option']::text[],
  true,
  147,
  30,
  'Gold-standard unbounded knapsack problem teaching amount-indexed DP states and sentinel Infinity values.',
  'Initialize dp[0..amount] = Infinity (with dp[0] = 0); for a = 1..amount, dp[a] = min(dp[a], 1 + dp[a - coin]).',
  'O(amount * coins)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'coin-change-ii',
  518,
  'Coin Change II',
  'medium',
  'https://leetcode.com/problems/coin-change-ii/',
  'Combination Order Unbounded Knapsack',
  ARRAY['Loop Ordering Invariant', '1D Tabulation']::text[],
  false,
  148,
  30,
  'Crucial contrast with Coin Change / Climbing Stairs: putting coins in the outer loop avoids permutation double-counting.',
  'Loop `for (int coin : coins)` OUTER, and `for (int a = coin; a <= amount; a++)` INNER summing `dp[a] += dp[a - coin]`.',
  'O(amount * coins)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Reverse Capacity Iteration', 'Parity Early Exit']::text[],
  false,
  149,
  35,
  'Proves why 0/1 knapsack iterates capacities backward (from target down to num) so items aren''t reused.',
  'If totalSum is odd return false; otherwise track reachable sums up to totalSum // 2 iterating backward.',
  'O(n * sum)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'longest-increasing-subsequence',
  300,
  'Longest Increasing Subsequence',
  'medium',
  'https://leetcode.com/problems/longest-increasing-subsequence/',
  '1D Subsequence DP / Patience Search',
  ARRAY['Binary Search Optimization', 'Prefix Subsequence']::text[],
  false,
  150,
  30,
  'Core 1D subsequence formulation comparing O(n^2) DP transitions with O(n log n) tails binary search.',
  'For O(n^2): dp[i] = max(dp[j] + 1) over all j < i where nums[j] < nums[i].',
  'O(n^2) / O(n log n)',
  'O(n)',
  ARRAY['dynamic-programming', 'binary-search']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'longest-common-subsequence',
  1143,
  'Longest Common Subsequence',
  'medium',
  'https://leetcode.com/problems/longest-common-subsequence/',
  '2D Dual-String Subsequence DP',
  ARRAY['String Comparison Table', 'Edit Distance Base']::text[],
  false,
  151,
  35,
  'Canonical 2-string DP framework underpinning Edit Distance, Diff, and Interleaving problems.',
  'If text1[i] == text2[j] take 1 + dp[i+1][j+1]; else max(dp[i+1][j], dp[i][j+1]).',
  'O(m * n)',
  'O(m * n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'knapsack-and-subsequences'),
  'distinct-subsequences',
  115,
  'Distinct Subsequences',
  'hard',
  'https://leetcode.com/problems/distinct-subsequences/',
  '2D Counting Subsequence DP',
  ARRAY['Prefix String Match', 'Space Compression']::text[],
  false,
  152,
  45,
  'Hard extension of LCS that counts matching subsequences instead of maximizing length.',
  'Set dp[i][0] = 1 (empty target has 1 match). When s.charAt(i - 1) == t.charAt(j - 1), add dp[i - 1][j - 1] + dp[i - 1][j]; otherwise copy dp[i - 1][j].',
  'O(m * n)',
  'O(m * n)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'best-time-to-buy-and-sell-stock-iv',
  188,
  'Best Time to Buy and Sell Stock IV',
  'hard',
  'https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iv/',
  'State-Machine Transaction DP',
  ARRAY['Hold / Sold States', 'Greedy Shortcut for Large k']::text[],
  false,
  153,
  45,
  'Capstone state-machine DP balancing at most k buy/sell transactions cleanly.',
  'Track buy[t] (best profit holding after t-th buy) and sell[t] (best profit flat after t-th sell) for t = 1..k, updating across each day''s price.',
  'O(n * k)',
  'O(k)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'dynamic-programming'),
  (select id from public.concepts where slug = 'dynamic-programming-1d-2d'),
  'burst-balloons',
  312,
  'Burst Balloons',
  'hard',
  'https://leetcode.com/problems/burst-balloons/',
  'Interval DP (Last Action Choice)',
  ARRAY['Sentinel Padding', 'Divide & Conquer DP']::text[],
  false,
  154,
  50,
  'Classic Interval DP trick: reverse the timeline and choose which balloon pops LAST inside (left, right).',
  'Pad nums with 1 at both ends, then compute dp[l][r] over increasing lengths choosing k as the last balloon burst: dp[l][k] + dp[k][r] + arr[l] * arr[k] * arr[r].',
  'O(n^3)',
  'O(n^2)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['HashMap Children Nodes', 'O(L) Prefix Lookup']::text[],
  true,
  155,
  25,
  'Direct hands-on implementation separating full-word isEnd flags from prefix startsWith walks.',
  'Each TrieNode stores children map + boolean isEnd; share prefixes step by step per character.',
  'O(L) per op',
  'O(total chars)',
  ARRAY['trie', 'design', 'string']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['Backtracking on Trie', 'Design']::text[],
  false,
  156,
  35,
  'Extends basic Trie search with DFS branching over all child keys whenever ''.'' wildcard appears.',
  'Follow children[ch] normally; when ch == ''.'', iterate dfs(i + 1, child) over all children.',
  'O(L) / exponential wildcards',
  'O(total chars)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'tries'),
  (select id from public.concepts where slug = 'tries-prefix-trees'),
  'replace-words',
  648,
  'Replace Words',
  'medium',
  'https://leetcode.com/problems/replace-words/',
  'Shortest Prefix Termination Trie',
  ARRAY['Tokenization', 'Greedy Prefix Stop']::text[],
  false,
  157,
  22,
  'Shows Trie early exit: stop the instant you hit node.isEnd == True to yield the shortest root.',
  'Insert dictionary roots into a Trie, then walk each sentence word collecting characters until isEnd is reached.',
  'O(D + S)',
  'O(D)',
  ARRAY['trie', 'string', 'hash-table']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'tries'),
  (select id from public.concepts where slug = 'tries-prefix-trees'),
  'search-suggestions-system',
  1268,
  'Search Suggestions System',
  'medium',
  'https://leetcode.com/problems/search-suggestions-system/',
  'Autocomplete Prefix Trie',
  ARRAY['Lexicographical Top-3 Cache', 'Binary Search Option']::text[],
  false,
  158,
  30,
  'Classic real-world search-box autocomplete storing top-3 sorted suggestions along Trie prefix nodes.',
  'Sort products first, then store up to 3 product strings per visited Trie node on insert.',
  'O(N log N + totalChars)',
  'O(totalChars)',
  ARRAY['trie', 'string', 'sorting']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'tries'),
  (select id from public.concepts where slug = 'tries-prefix-trees'),
  'word-search-ii',
  212,
  'Word Search II',
  'hard',
  'https://leetcode.com/problems/word-search-ii/',
  'Trie-Guided Grid Backtracking',
  ARRAY['Multi-Word Simultaneous Search', 'Trie Pruning']::text[],
  false,
  159,
  45,
  'Hard capstone combining Word Search DFS with a Trie to prune dead dictionary branches across dozens of words at once.',
  'Store words inside a Trie, walk grid DFS along active Trie nodes, and prune leaf nodes after finding words.',
  'O(M * N * 3^L)',
  'O(total dictionary chars)',
  ARRAY['trie', 'backtracking', 'matrix']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['O(1) Extra Space', 'Bitwise Identity']::text[],
  true,
  160,
  12,
  'Classic proof of XOR self-cancellation (x ^ x = 0 and x ^ 0 = x) avoiding O(n) hash maps.',
  'XOR every number into a single accumulator starting at 0.',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['n & (n - 1) Trick', 'Set Bit Counting']::text[],
  true,
  161,
  15,
  'Teaches n &= (n - 1)—jumping directly across set bits only instead of checking all 32 positions.',
  'Loop while n != 0: n &= (n - 1) clears the lowest set bit.',
  'O(k) set bits',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['i >> 1 Transition', 'Parity Masking']::text[],
  true,
  162,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  (select id from public.concepts where slug = 'bit-manipulation'),
  'missing-number',
  268,
  'Missing Number',
  'easy',
  'https://leetcode.com/problems/missing-number/',
  'Index-Value XOR Pairing',
  ARRAY['Overflow-Safe XOR', 'Gauss Sum Alternative']::text[],
  true,
  163,
  15,
  'Shows overflow-free O(1)-space missing value discovery by XORing indices [0..n] against nums[].',
  'Start res = len(nums), then XOR res ^= i ^ nums[i] for every index i.',
  'O(n)',
  'O(1)',
  ARRAY['bit-manipulation', 'array', 'math']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  (select id from public.concepts where slug = 'bit-manipulation'),
  'reverse-bits',
  190,
  'Reverse Bits',
  'easy',
  'https://leetcode.com/problems/reverse-bits/',
  '32-Round Bit Shift Reassembly',
  ARRAY['Least Significant Bit Mask', 'Left/Right Shift']::text[],
  false,
  164,
  20,
  'Practices extracting LSBs via (n & 1) and shifting bits left into a reversed 32-bit integer.',
  'Repeat 32 times: res = (res << 1) | (n & 1); n >>= 1.',
  'O(1) 32 iterations',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'bit-manipulation'),
  (select id from public.concepts where slug = 'bit-manipulation'),
  'sum-of-two-integers',
  371,
  'Sum of Two Integers',
  'medium',
  'https://leetcode.com/problems/sum-of-two-integers/',
  'Bitwise Half-Adder Carry Loop',
  ARRAY['XOR Sum + AND Carry', '32-Bit Masking']::text[],
  false,
  165,
  30,
  'Deconstructs hardware binary addition: XOR gives sum without carry, AND << 1 propagates carry bits.',
  'In Java `int` is already 32-bit two''s complement: loop `while (b != 0)`, compute `carry = (a & b) << 1`, `a = a ^ b`, `b = carry`.',
  'O(1) 32 bits',
  'O(1)',
  ARRAY['bit-manipulation', 'math']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'segment-trees-range-queries'),
  'range-sum-query-mutable',
  307,
  'Range Sum Query - Mutable',
  'medium',
  'https://leetcode.com/problems/range-sum-query-mutable/',
  'Fenwick Tree / Segment Tree',
  ARRAY['Lowest Set Bit i & -i', 'O(log n) Point Update']::text[],
  true,
  166,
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'segment-trees-and-fenwick'),
  'count-of-smaller-numbers-after-self',
  315,
  'Count of Smaller Numbers After Self',
  'hard',
  'https://leetcode.com/problems/count-of-smaller-numbers-after-self/',
  'Coordinate Compression + Fenwick Tree',
  ARRAY['Inversion Count', 'Merge Sort Alternative']::text[],
  false,
  167,
  45,
  'Signature Hard application combining rank compression with Fenwick prefix queries while scanning right-to-left.',
  'Map sorted unique values to 1..m ranks; walk right-to-left querying prefix(rank - 1) then incrementing update(rank, +1).',
  'O(n log n)',
  'O(n)',
  ARRAY['binary-indexed-tree', 'segment-tree', 'merge-sort']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'segment-trees-range-queries'),
  'longest-increasing-subsequence-ii',
  2407,
  'Longest Increasing Subsequence II',
  'hard',
  'https://leetcode.com/problems/longest-increasing-subsequence-ii/',
  'Range Max Segment Tree DP',
  ARRAY['Value-Indexed Query', 'O(n log M)']::text[],
  false,
  168,
  45,
  'Showcases Segment Tree optimization speeding O(n^2) bounded-difference LIS transitions down to O(n log M).',
  'For each num, query Segment Tree max over [max(1, num - k), num - 1], add 1, and point-update tree[num].',
  'O(n log M)',
  'O(M)',
  ARRAY['segment-tree', 'dynamic-programming']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'minimum-spanning-trees-prim-kruskal'),
  'min-cost-to-connect-all-points',
  1584,
  'Min Cost to Connect All Points',
  'medium',
  'https://leetcode.com/problems/min-cost-to-connect-all-points/',
  'Minimum Spanning Tree (Prim / Kruskal)',
  ARRAY['Manhattan Distance Graph', 'Union-Find Option']::text[],
  true,
  169,
  40,
  'Cleanest Minimum Spanning Tree application connecting 2D points using Prim''s heap or Kruskal''s DSU.',
  'For dense complete graphs, Prim''s algorithm using a Min Heap (or O(n^2) array scan) connects all n points cleanly.',
  'O(n^2 log n) / O(n^2)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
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
  ARRAY['BFS Shortest Path Bounded Hops', 'Snapshot Relaxation']::text[],
  true,
  170,
  40,
  'Demonstrates where naive Dijkstra fails on hop constraints and Bellman-Ford wave relaxation excels.',
  'Run k + 1 waves relaxing all flights using a snapshot copy of the previous wave''s dist[] array.',
  'O(K * E)',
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
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;
insert into public.questions (
  stage_id, concept_id, slug, leetcode_number, title, difficulty,
  leetcode_url, pattern_name, additional_patterns, is_foundational,
  order_index, estimated_minutes, why_recommended, beginner_hint,
  expected_time_complexity, expected_space_complexity, tags
)
values (
  (select id from public.roadmap_stages where slug = 'advanced-topics'),
  (select id from public.concepts where slug = 'advanced-graph-algorithms'),
  'find-the-city-with-the-smallest-number-of-neighbors-at-a-threshold-distance',
  1334,
  'Find the City With the Smallest Number of Neighbors at a Threshold Distance',
  'medium',
  'https://leetcode.com/problems/find-the-city-with-the-smallest-number-of-neighbors-at-a-threshold-distance/',
  'Floyd-Warshall All-Pairs Shortest Path',
  ARRAY['Multi-Source Shortest Paths', 'Tie-Breaking Max ID']::text[],
  false,
  171,
  35,
  'Classic n <= 100 all-pairs shortest path benchmark implementing Floyd-Warshall in 15 lines.',
  'Initialize dist[i][j] = weight, loop k -> i -> j updating dist[i][j] = min(dist[i][j], dist[i][k] + dist[k][j]).',
  'O(V^3)',
  'O(V^2)',
  ARRAY['graph', 'shortest-path', 'floyd-warshall']::text[]
)
on conflict (slug) do update set
  stage_id = excluded.stage_id,
  concept_id = excluded.concept_id,
  leetcode_number = excluded.leetcode_number,
  title = excluded.title,
  difficulty = excluded.difficulty,
  leetcode_url = excluded.leetcode_url,
  pattern_name = excluded.pattern_name,
  additional_patterns = excluded.additional_patterns,
  is_foundational = excluded.is_foundational,
  order_index = excluded.order_index,
  estimated_minutes = excluded.estimated_minutes,
  why_recommended = excluded.why_recommended,
  beginner_hint = excluded.beginner_hint,
  expected_time_complexity = excluded.expected_time_complexity,
  expected_space_complexity = excluded.expected_space_complexity,
  tags = excluded.tags;

-- Keep exactly one primary question_concepts mapping aligned with questions.concept_id
delete from public.question_concepts qc
using public.questions q
where qc.question_id = q.id
  and qc.is_primary = true
  and qc.concept_id is distinct from q.concept_id;

insert into public.question_concepts (question_id, concept_id, is_primary)
select id, concept_id, true
from public.questions
where concept_id is not null
on conflict (question_id, concept_id) do update
  set is_primary = excluded.is_primary;

commit;

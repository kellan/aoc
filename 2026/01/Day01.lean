/-!
# Day 1: Dusty Shed — a first lesson in formal verification

The puzzle (full text in `01/puzzle.md`): the input is a list of ID numbers, one per
line.

* Part 1: multiply together the three IDs that appear **most** often.
* Part 2: multiply together the three IDs that appear **least** often.

You already know how to make Lean compute the answer. This file is about something
else: making Lean *certify* that the program is right, for every possible input, not
only the ones we tested.

## The plan

Verified programs almost always have the same four parts, and it is worth keeping
them visibly separate.

1. **Specification.** A statement of what a correct answer *is*. No algorithm.
2. **Implementation.** An ordinary program.
3. **Proof.** A theorem saying the implementation satisfies the specification.
4. **Tests and parsing.** The glue we check by running rather than by proving.

A reader who wants to know what has been guaranteed only needs to read part 1 and the
*statements* of the theorems in part 3. The proofs themselves are checked by Lean, so
nobody has to take them on trust. That is why the specification should be short and
plain: it is the only place a mistake can hide.

## Notation used in this file

Lean code is often full of Unicode symbols. Nearly all of them have plain spellings,
and this file uses the plain ones:

| plain spelling  | symbol you will see elsewhere | meaning              |
| --------------- | ----------------------------- | -------------------- |
| `forall x, P x` | `∀ x, P x`                    | for every `x`        |
| `A -> B`        | `A → B`                       | if `A` then `B`      |
| `A <-> B`       | `A ↔ B`                       | `A` exactly when `B` |
| `Not A`         | `¬ A`                         | `A` is false         |
| `a <= b`        | `a ≤ b`                       | less than or equal   |
| `fun x => e`    | `λ x => e`, `fun x ↦ e`       | anonymous function   |

The one symbol with no plain spelling is `x ∈ l`, read "`x` is in `l`" and typed
`\in` in the editor.

Comments come in three kinds. `--` is an ordinary comment. `/-- ... -/` is a *doc
comment*: it attaches to the next declaration and shows up when you hover over its
name. `/-! ... -/` (like this block) is free-standing prose for the reader.
-/

-- A namespace prefixes every name in the file, so `part1` here is really
-- `Day01.part1` and cannot clash with `Day02.part1`.
namespace Day01

/-!
## Part 1 of the plan: the specification

### Two kinds of truth: `Bool` and `Prop`

Lean has two types that both look like "true or false", and telling them apart is the
first hurdle.

* `Bool` is data. A `Bool` is either `true` or `false`, and a program can compute one
  and branch on it. `3 <= 5` evaluated as a `Bool` is `true`.
* `Prop` is the type of *statements*. A `Prop` is something you can prove. "Every
  list has a length" is a `Prop`. It is not computed; it is established by a proof.

Programs use `Bool`. Specifications and theorems use `Prop`. The specification below
is a `Prop`, which is why it is free to say "for every `y` in the list" without
worrying about how one would check that efficiently.

### Saying it once

Parts 1 and 2 are the same question asked with opposite rankings: "which three
distinct values come first when ranked by ...". So we describe the question for an
arbitrary ranking, and plug in the two rankings afterwards. Stating things once, in
general form, is a habit worth forming early: one definition and one proof then serve
both parts.

A *ranking* here is a function `before : Nat -> Nat -> Bool`, where `before x y`
answers "may `x` be placed ahead of `y`?". It returns a `Bool` because the sorting
function in the implementation will need to run it.
-/

/-- `IsFirstK before l k chosen` is the statement: "`chosen` is a correct selection of
the `k` best-ranked distinct values of `l`".

A `structure` whose type is `Prop` is a bundle of conditions that must all hold.
Each field is one condition, and its name is how proofs refer to it later. -/
structure IsFirstK (before : Nat -> Nat -> Bool) (l : List Nat) (k : Nat)
    (chosen : List Nat) : Prop where
  /-- No value is selected twice. (`Nodup` means "no duplicates".) -/
  nodup : chosen.Nodup
  /-- Exactly `k` values are selected. -/
  length : chosen.length = k
  /-- Every selected value really occurs in the list. -/
  subset : forall x, x ∈ chosen -> x ∈ l
  /-- Every selected value may be placed ahead of every value that was passed over. -/
  dominates : forall x, x ∈ chosen -> forall y, y ∈ l -> Not (y ∈ chosen) -> before x y = true

/-- The ranking for part 1: `x` goes ahead of `y` when it occurs at least as often.

`l.count x` is how many times `x` occurs in `l`. The comparison `<=` is a statement
(a `Prop`); `decide` turns a statement that Lean knows how to check mechanically into
the corresponding `Bool`. -/
def moreCommon (l : List Nat) (x y : Nat) : Bool :=
  decide (l.count y <= l.count x)

/-- The ranking for part 2: `x` goes ahead of `y` when it occurs at most as often. -/
def lessCommon (l : List Nat) (x y : Nat) : Bool :=
  decide (l.count x <= l.count y)

/-!
Notice what the specification does *not* say. It does not mention sorting, hash maps,
or any other technique. It also does not claim the selection is unique, and in fact
it is not always: if the third and fourth most common IDs occur equally often, there
are two correct selections with different products. Writing the specification down
is what brought that to light. We come back to it in "Is the puzzle well posed?".

## Part 2 of the plan: the implementation

The first implementation should be the one that is easiest to *reason about*. Speed
comes later, and separately (see the closing notes). Three steps:

1. remove duplicates,
2. sort by the ranking,
3. keep the first `k`.
-/

/-- Remove duplicates, keeping the last occurrence of each value.

Lean's library has `List.eraseDups`, but few theorems about it. We will need two
facts about de-duplication, and a definition this small lets us prove them in a few
lines. Choosing definitions that are convenient to prove things about is a large
part of the craft.

The definition is by *pattern matching*: one line for the empty list `[]`, one for a
list `a :: rest` that starts with `a`. The function calls itself only on `rest`,
which is smaller, so Lean can see that it terminates. -/
def dedup : List Nat -> List Nat
  | [] => []
  | a :: rest => if a ∈ dedup rest then dedup rest else a :: dedup rest

/-- The `k` best-ranked distinct values of `l`. `mergeSort` and `take` are library
functions. -/
def firstK (before : Nat -> Nat -> Bool) (l : List Nat) (k : Nat) : List Nat :=
  ((dedup l).mergeSort before).take k

def part1 (ids : List Nat) : Nat := (firstK (moreCommon ids) ids 3).prod
def part2 (ids : List Nat) : Nat := (firstK (lessCommon ids) ids 3).prod

/-!
## Part 3 of the plan: the proof

### How to read a theorem

    theorem name (hypotheses) : statement := by
      tactics

Everything before the `:` is assumed, the statement after it is what gets proved, and
`by` starts a *tactic proof*: a list of instructions that transform the goal step by
step until nothing is left to prove. Put your cursor on any line of a proof in the
editor and the side panel shows what is known and what remains at that point. Proofs
are written, and best read, with that panel open.

The tactics used in this file:

| tactic          | what it does                                                        |
| --------------- | ------------------------------------------------------------------- |
| `intro h`       | to prove `A -> B`, assume `A` (calling it `h`) and prove `B`        |
| `exact e`       | finish: `e` is precisely the thing to be proved                     |
| `apply f`       | `f` proves the goal provided its own hypotheses hold; prove those   |
| `have h : A := e` | establish an intermediate fact `A` and name it `h`                |
| `rw [e]`        | rewrite the goal using the equation `e`                             |
| `simp [...]`    | simplify using the library's rewrite rules plus the listed facts    |
| `omega`         | settle a goal that is plain arithmetic on whole numbers             |
| `induction`     | prove something for all lists: the empty one, then one item longer  |
| `by_cases h : A` | split into the case where `A` holds and the case where it does not |
| `cases h`       | split a fact of the form "this or that" into its alternatives       |
| `constructor`   | to prove `A <-> B`, prove each direction separately                 |

A few other pieces of proof syntax appear below:

* A line starting with `.` works on one goal at a time when a step has produced
  several. (You will also see it written `·`.)
* `(by simp)` in the middle of an expression means "this small fact is needed here;
  prove it with `simp`".
* A fact `h : A <-> B` can be used in either direction: `h.mp` turns `A` into `B`,
  and `h.mpr` turns `B` into `A`.
* A fact `h : A ∧ B` ("A and B", typed `\and`) has two halves, `h.left` and
  `h.right`. `And.intro` builds one from its halves.
* `absurd h1 h2` finishes a proof when `h1` and `h2` contradict each other.
* `simpa using h` means: simplify both the goal and `h`, then they should match.

### Warm-up: two facts about `dedup`

Small supporting facts are called *lemmas*. Lean makes no distinction between a lemma
and a theorem; both use the keyword `theorem`.
-/

/-- De-duplicating does not change which values are present.

The proof is by induction on the list. In the second case the *induction hypothesis*
`ih` says the claim already holds for `rest`, and we must show it for `b :: rest`. -/
theorem mem_dedup (l : List Nat) : forall a, a ∈ dedup l <-> a ∈ l := by
  induction l with
  | nil =>
    intro a
    -- `simp [dedup]` unfolds the definition; both sides say "a is in the empty list"
    simp [dedup]
  | cons b rest ih =>
    intro a
    -- Follow the `if` in the definition of `dedup`. Once `h` settles the condition,
    -- the library facts `ite_true` and `ite_false` pick the branch. (`ite` is the
    -- library's name for if-then-else.)
    by_cases h : b ∈ dedup rest
    . -- `b` was already present, so `dedup (b :: rest)` is just `dedup rest`.
      simp only [dedup, h, ite_true]
      constructor
      . intro ha
        -- `(ih a).mp` uses the left-to-right direction of `ih a`; `.mpr` is the other.
        exact List.mem_cons_of_mem b ((ih a).mp ha)
      . intro ha
        cases List.mem_cons.mp ha with
        | inl a_eq_b =>
          rw [a_eq_b]
          exact h
        | inr a_in_rest => exact (ih a).mpr a_in_rest
    . -- `b` is new, so `dedup (b :: rest)` is `b :: dedup rest`.
      simp only [dedup, h, ite_false]
      simp [ih a]

/-- The result of de-duplicating has no duplicates. -/
theorem nodup_dedup (l : List Nat) : (dedup l).Nodup := by
  induction l with
  | nil => simp [dedup]
  | cons b rest ih =>
    by_cases h : b ∈ dedup rest
    . simp only [dedup, h, ite_true]
      exact ih
    . simp only [dedup, h, ite_false]
      -- A list `b :: t` has no duplicates when `b` is not in `t` and `t` has none.
      exact List.nodup_cons.mpr (And.intro h ih)

/-!
### The main theorem

This is the statement we are here for. In words:

> Take any ranking that is transitive and total. If the list has at least `k`
> distinct values, then `firstK` returns a correct selection of the `k` best.

The two conditions on the ranking are not decoration. A sorting routine only produces
a sorted list when the comparison it is given behaves like an ordering, and the
library's theorem about `mergeSort` asks for exactly these two facts. (`||` is "or"
on `Bool`.)

A note on brackets. Arguments in `{curly braces}` are *implicit*: Lean works them out
from the other arguments, so callers do not write them. Arguments in `(parentheses)`
are explicit.
-/

theorem firstK_spec {before : Nat -> Nat -> Bool} {l : List Nat} {k : Nat}
    (trans : forall a b c, before a b = true -> before b c = true -> before a c = true)
    (total : forall a b, (before a b || before b a) = true)
    (enough : k <= (dedup l).length) :
    IsFirstK before l k (firstK before l k) := by
  -- Name the fully sorted list of distinct values, and collect what the library
  -- tells us about it.
  let sorted := (dedup l).mergeSort before
  -- (1) Sorting only rearranges. `List.Perm s t` means "s is a rearrangement of t".
  have perm : List.Perm sorted (dedup l) := List.mergeSort_perm (dedup l) before
  -- (2) The result is in order. `Pairwise R` means `R x y` holds whenever `x` comes
  --     before `y` in the list.
  have ordered : sorted.Pairwise (fun x y => before x y = true) :=
    List.pairwise_mergeSort trans total (dedup l)
  -- Split the sorted list into the part we keep and the part we discard. "In order"
  -- for a list `front ++ back` includes: everything in `front` precedes everything
  -- in `back`. That is the heart of the argument.
  rw [<- List.take_append_drop k sorted, List.pairwise_append] at ordered
  have front_before_back :
      forall x, x ∈ sorted.take k -> forall y, y ∈ sorted.drop k -> before x y = true :=
    ordered.right.right
  -- A structure is proved by giving each field. `firstK before l k` is, by
  -- definition, `sorted.take k`.
  exact {
    nodup := by
      -- `sorted` has no duplicates (it rearranges `dedup l`), and taking a prefix of
      -- a duplicate-free list cannot introduce any.
      have sorted_nodup : sorted.Nodup := perm.nodup_iff.mpr (nodup_dedup l)
      exact List.Nodup.sublist (List.take_sublist k sorted) sorted_nodup
    length := by
      -- Taking `k` items from a list of at least `k` items gives exactly `k`.
      have same_length : ((dedup l).mergeSort before).length = (dedup l).length :=
        perm.length_eq
      simp only [firstK, List.length_take]
      omega
    subset := by
      intro x x_chosen
      -- in the prefix, so in `sorted`, so in `dedup l`, so in `l`
      have in_sorted : x ∈ sorted := List.mem_of_mem_take x_chosen
      have in_dedup : x ∈ dedup l := perm.mem_iff.mp in_sorted
      exact (mem_dedup l x).mp in_dedup
    dominates := by
      intro x x_chosen y y_in_l y_not_chosen
      -- `y` occurs in `l`, so it is somewhere in `sorted` ...
      have y_in_sorted : y ∈ sorted := perm.mem_iff.mpr ((mem_dedup l y).mpr y_in_l)
      -- ... and `sorted` is its first `k` items followed by the rest ...
      rw [<- List.take_append_drop k sorted] at y_in_sorted
      -- ... so `y` is in one part or the other.
      cases List.mem_append.mp y_in_sorted with
      | inl y_in_front => exact absurd y_in_front y_not_chosen
      | inr y_in_back => exact front_before_back x x_chosen y y_in_back
  }

/-!
### Specialising to the two parts

All that is left is to check that the two concrete rankings are transitive and total.
Both checks are arithmetic on counts, which `omega` handles once `simp` has unfolded
the definitions and translated `Bool` back into statements.
-/

theorem part1_spec {ids : List Nat} (enough : 3 <= (dedup ids).length) :
    IsFirstK (moreCommon ids) ids 3 (firstK (moreCommon ids) ids 3) := by
  apply firstK_spec
  . intro a b c
    simp only [moreCommon, decide_eq_true_eq]
    omega
  . intro a b
    simp only [moreCommon, Bool.or_eq_true, decide_eq_true_eq]
    omega
  . exact enough

theorem part2_spec {ids : List Nat} (enough : 3 <= (dedup ids).length) :
    IsFirstK (lessCommon ids) ids 3 (firstK (lessCommon ids) ids 3) := by
  apply firstK_spec
  . intro a b c
    simp only [lessCommon, decide_eq_true_eq]
    omega
  . intro a b
    simp only [lessCommon, Bool.or_eq_true, decide_eq_true_eq]
    omega
  . exact enough

/-!
## Is the puzzle well posed?

We have shown that `firstK` returns *a* correct selection. Is it *the* correct
selection? Not necessarily. With IDs `[1, 1, 2, 3]` and `k = 2`, both `[1, 2]` and
`[1, 3]` satisfy `IsFirstK`, and their products differ. A puzzle input like that
would have no single right answer, and two honest programs could disagree.

A specification that admits several answers is a common and useful discovery. The
remedy is to find the condition under which the answer is unique and prove it. Here
the condition is: **no passed-over value ties with a selected one.**

Two supporting lemmas come first. Both are proved by induction, removing one value at
a time with the library function `List.erase`. The keyword `generalizing` makes the
induction hypothesis apply to every list `big`, not only the one we started with,
which we need because we apply it to `big.erase a`.
-/

/-- A duplicate-free list is no longer than any list that contains all its values. -/
theorem length_le_of_nodup_of_subset {small big : List Nat}
    (small_nodup : small.Nodup) (sub : forall x, x ∈ small -> x ∈ big) :
    small.length <= big.length := by
  induction small generalizing big with
  | nil => simp
  | cons a rest ih =>
    -- From "a :: rest has no duplicates": `a` is not in `rest`, and `rest` has none.
    have parts := List.nodup_cons.mp small_nodup
    have a_in_big : a ∈ big := sub a (by simp)
    -- Every value of `rest` is still in `big` after erasing `a`, since it is not `a`.
    have rest_sub : forall x, x ∈ rest -> x ∈ big.erase a := by
      intro x x_in_rest
      have x_ne_a : Not (x = a) := by
        intro x_eq_a
        rw [x_eq_a] at x_in_rest
        exact parts.left x_in_rest
      exact (List.mem_erase_of_ne x_ne_a).mpr (sub x (by simp [x_in_rest]))
    have shorter := ih parts.right rest_sub
    -- Erasing a value that is present shortens the list by one.
    rw [List.length_erase_of_mem a_in_big] at shorter
    have big_nonempty : 0 < big.length := List.length_pos_of_mem a_in_big
    simp only [List.length_cons]
    omega

/-- The pigeonhole principle: if a duplicate-free list sits inside a list that is no
longer than it, the two have the same values. -/
theorem subset_of_nodup_of_length_le {small big : List Nat}
    (small_nodup : small.Nodup) (sub : forall x, x ∈ small -> x ∈ big)
    (not_longer : big.length <= small.length) :
    forall x, x ∈ big -> x ∈ small := by
  induction small generalizing big with
  | nil =>
    -- `big` has length at most 0, so it is empty and the claim holds trivially.
    have big_empty : big = [] := List.eq_nil_of_length_eq_zero (by simpa using not_longer)
    simp [big_empty]
  | cons a rest ih =>
    have parts := List.nodup_cons.mp small_nodup
    have a_in_big : a ∈ big := sub a (by simp)
    have rest_sub : forall x, x ∈ rest -> x ∈ big.erase a := by
      intro x x_in_rest
      have x_ne_a : Not (x = a) := by
        intro x_eq_a
        rw [x_eq_a] at x_in_rest
        exact parts.left x_in_rest
      exact (List.mem_erase_of_ne x_ne_a).mpr (sub x (by simp [x_in_rest]))
    have erased_not_longer : (big.erase a).length <= rest.length := by
      rw [List.length_erase_of_mem a_in_big]
      simp only [List.length_cons] at not_longer
      omega
    have back := ih parts.right rest_sub erased_not_longer
    intro x x_in_big
    by_cases x_eq_a : x = a
    . simp [x_eq_a]
    . exact List.mem_cons_of_mem a (back x ((List.mem_erase_of_ne x_eq_a).mpr x_in_big))

/-- **Uniqueness.** Suppose `chosen` is a correct selection in which no passed-over
value may be placed ahead of a selected one (no ties). Then every other correct
selection `other` has exactly the same values. -/
theorem IsFirstK.same_values {before : Nat -> Nat -> Bool} {l chosen other : List Nat}
    {k : Nat} (h_chosen : IsFirstK before l k chosen) (h_other : IsFirstK before l k other)
    (no_ties : forall x, x ∈ chosen -> forall y, y ∈ l -> Not (y ∈ chosen) ->
      before y x = false) :
    forall a, a ∈ other <-> a ∈ chosen := by
  have same_length : chosen.length = other.length := by
    rw [h_chosen.length, h_other.length]
  -- The key step: everything in `other` is in `chosen`.
  have other_sub : forall y, y ∈ other -> y ∈ chosen := by
    intro y y_in_other
    -- Proof by contradiction: suppose `y` is in `other` but not in `chosen`.
    apply Classical.byContradiction
    intro y_not_chosen
    -- Then every `x` in `chosen` must be in `other` ...
    have chosen_sub : forall x, x ∈ chosen -> x ∈ other := by
      intro x x_chosen
      apply Classical.byContradiction
      intro x_not_other
      -- ... because otherwise `other` selected `y` over `x`, so `y` may go ahead of
      -- `x`, while `no_ties` says it may not.
      have y_ahead : before y x = true :=
        h_other.dominates y y_in_other x (h_chosen.subset x x_chosen) x_not_other
      have y_not_ahead : before y x = false :=
        no_ties x x_chosen y (h_other.subset y y_in_other) y_not_chosen
      rw [y_ahead] at y_not_ahead
      -- `y_not_ahead` now reads `true = false`, which is impossible.
      exact Bool.noConfusion y_not_ahead
    -- But then, by pigeonhole, `other` is inside `chosen` after all, including `y`.
    have y_chosen : y ∈ chosen :=
      subset_of_nodup_of_length_le h_chosen.nodup chosen_sub (by omega) y y_in_other
    exact y_not_chosen y_chosen
  -- Pigeonhole once more gives the other direction.
  have chosen_sub : forall x, x ∈ chosen -> x ∈ other :=
    subset_of_nodup_of_length_le h_other.nodup other_sub (by omega)
  intro a
  exact Iff.intro (other_sub a) (chosen_sub a)

/-- A product does not depend on the order of its factors.

This is induction on the *reason* two lists are rearrangements of each other. The
library defines `List.Perm` by four rules, and there is one case for each. -/
theorem prod_eq_of_perm {s t : List Nat} (h : List.Perm s t) : s.prod = t.prod := by
  induction h with
  | nil => rfl                                        -- both lists are empty
  | cons a _ ih => simp [ih]                          -- same head, rearranged tails
  | swap a b rest => simp [Nat.mul_left_comm]         -- first two items exchanged
  | trans _ _ ih1 ih2 => exact ih1.trans ih2          -- two rearrangements in a row

/-- **The answer to part 1 is well defined when there are no ties.** If someone hands
us any correct selection `chosen` of the three most common IDs, and no passed-over
ID occurs as often as a selected one, then `part1` returns the product of `chosen`.

So under that condition every correct program must print the same number that ours
does. -/
theorem part1_unique {ids chosen : List Nat}
    (h_chosen : IsFirstK (moreCommon ids) ids 3 chosen)
    (no_ties : forall x, x ∈ chosen -> forall y, y ∈ ids -> Not (y ∈ chosen) ->
      ids.count y < ids.count x) :
    part1 ids = chosen.prod := by
  -- `chosen` itself is evidence that there are at least three distinct IDs.
  have enough : 3 <= (dedup ids).length := by
    rw [<- h_chosen.length]
    apply length_le_of_nodup_of_subset h_chosen.nodup
    intro x x_chosen
    exact (mem_dedup ids x).mpr (h_chosen.subset x x_chosen)
  -- So our implementation's selection is correct too, by the main theorem ...
  have ours := part1_spec enough
  -- ... and therefore has the same values as `chosen`.
  have same := h_chosen.same_values ours (by
    intro x x_chosen y y_in_ids y_not_chosen
    have strictly_fewer := no_ties x x_chosen y y_in_ids y_not_chosen
    simp only [moreCommon, decide_eq_false_iff_not]
    omega)
  -- Two duplicate-free lists with the same values are rearrangements of each other,
  -- and rearranging does not change a product.
  apply prod_eq_of_perm
  exact (List.perm_ext_iff_of_nodup ours.nodup h_chosen.nodup).mpr same

/-- The same result for part 2. -/
theorem part2_unique {ids chosen : List Nat}
    (h_chosen : IsFirstK (lessCommon ids) ids 3 chosen)
    (no_ties : forall x, x ∈ chosen -> forall y, y ∈ ids -> Not (y ∈ chosen) ->
      ids.count x < ids.count y) :
    part2 ids = chosen.prod := by
  have enough : 3 <= (dedup ids).length := by
    rw [<- h_chosen.length]
    apply length_le_of_nodup_of_subset h_chosen.nodup
    intro x x_chosen
    exact (mem_dedup ids x).mpr (h_chosen.subset x x_chosen)
  have ours := part2_spec enough
  have same := h_chosen.same_values ours (by
    intro x x_chosen y y_in_ids y_not_chosen
    have strictly_more := no_ties x x_chosen y y_in_ids y_not_chosen
    simp only [lessCommon, decide_eq_false_iff_not]
    omega)
  apply prod_eq_of_perm
  exact (List.perm_ext_iff_of_nodup ours.nodup h_chosen.nodup).mpr same

/-!
## Part 4 of the plan: parsing and tests

Turning the input file into a `List Nat` is not verified. It is ordinary code,
checked the ordinary way: by running it. Keeping this layer thin keeps the unverified
part of the program small.

`#guard e` evaluates `e` while the file compiles and fails the build if the result is
not `true`. It is a test that cannot be forgotten.
-/

/-- One ID per line. Lines that are not numbers (such as a final empty line) are
skipped: `String.toNat?` returns `none` for them and `filterMap` drops the `none`s. -/
def parse (input : String) : List Nat :=
  (input.splitOn "\n").filterMap String.toNat?

/-- The example from the puzzle text. `include_str` reads a file at compile time. -/
def sample : List Nat := parse (include_str "../01/sample.txt")

#guard part1 sample == 186276
#guard part2 sample == 193050

-- The real input, with the answers the Advent of Code site accepted.
#guard part1 (parse (include_str "../01/input.txt")) == 71020800
#guard part2 (parse (include_str "../01/input.txt")) == 31507434

/-!
### From a test to a theorem

A `#guard` shows that our program prints 186276 on the sample. With the theorems
above we can say something stronger: 186276 is the answer *according to the
specification*, so any correct program prints it.

To do that we hand Lean the selection the puzzle text names, `[76, 57, 43]`, and have
it check the four conditions and the absence of ties. Every one of those is a finite
check on a concrete list, and the `decide` tactic proves such statements by simply
evaluating them.
-/

/-- The sample, written out, so that the theorem below is about an explicit list. -/
def sampleIds : List Nat :=
  [57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]

-- The parser really does produce this list from the file.
#guard sample == sampleIds

/-- The puzzle text's selection is correct according to our specification. -/
theorem sample_selection : IsFirstK (moreCommon sampleIds) sampleIds 3 [76, 57, 43] :=
  { nodup := by decide
    length := by decide
    subset := by decide
    dominates := by decide }

/-- So the answer to part 1 on the sample is 186276, and it is the only answer. -/
theorem sample_part1 : part1 sampleIds = 186276 := by
  have no_ties : forall x, x ∈ [76, 57, 43] -> forall y, y ∈ sampleIds ->
      Not (y ∈ [76, 57, 43]) -> sampleIds.count y < sampleIds.count x := by decide
  -- `part1_unique` gives `part1 sampleIds = [76, 57, 43].prod`, and that product
  -- evaluates to 186276.
  exact part1_unique sample_selection no_ties

/-!
## Closing notes

**What exactly has been established?**

* For every list of IDs with at least three distinct values, `part1` and `part2`
  multiply a selection that meets the specification (`part1_spec`, `part2_spec`).
* Whenever the "top three" is unambiguous, that product is the only possible answer
  (`part1_unique`, `part2_unique`).
* On the sample, the answer is 186276 by proof, not only by test (`sample_part1`).

**What is still taken on trust?**

* That `IsFirstK` says what the puzzle means. Lean cannot check that; a person has to
  read it. This is why specifications are kept short.
* That `parse` reads the file correctly. It is tested, not proved.
* Lean itself.

**Where would one go from here?**

* *Speed.* `l.count` rescans the list for every comparison. The standard approach is
  to leave everything above alone, write a second implementation that counts with a
  hash map, and prove one theorem: the fast version returns the same result as
  `firstK`. All the theorems here then apply to the fast version at no extra cost.
* *Automation.* Several proofs above are spelled out further than an experienced user
  would bother to. The `grind` tactic can discharge both `dedup` lemmas in one line
  each. Spelling them out is how one learns what the automation is doing.
* *Libraries.* Mathlib, the community mathematics library, already contains the
  pigeonhole and product lemmas proved by hand here.
-/

end Day01

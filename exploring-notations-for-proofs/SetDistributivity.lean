import Init

universe u
namespace ProofNotations

abbrev Set (α : Type u) := α → Prop
def inter {α : Type u} (A B : Set α) : Set α :=
  fun x => A x ∧ B x
def union {α : Type u} (A B : Set α) : Set α :=
  fun x => A x ∨ B x

local infixl:70 " ∩ " => inter
local infixl:65 " ∪ " => union

theorem inter_union_distrib {α : Type u} (A B C : Set α) :
    A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C) := by
  apply funext
  intro x
  apply propext
  constructor
  · intro hx
    change A x ∧ (B x ∨ C x) at hx
    change (A x ∧ B x) ∨ (A x ∧ C x)
    cases hx with
    | intro hA hBC =>
      cases hBC with
      | inl hB =>
        exact Or.inl (And.intro hA hB)
      | inr hC =>
        exact Or.inr (And.intro hA hC)
  · intro hx
    change (A x ∧ B x) ∨ (A x ∧ C x) at hx
    change A x ∧ (B x ∨ C x)
    cases hx with
    | inl hAB =>
      cases hAB with
      | intro hA hB =>
        exact And.intro hA (Or.inl hB)
    | inr hAC =>
      cases hAC with
      | intro hA hC =>
        exact And.intro hA (Or.inr hC)

end ProofNotations


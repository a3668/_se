namespace Ex

-- 排中律公理
axiom em (p : Prop) : p ∨ ¬p

-- 反向證明：構造性證明，不依賴任何公理（Tactic 版）
theorem imp_of_not_or {p q : Prop} (h : ¬p ∨ q) : p → q := by
  intro hp
  cases h with
  | inl hnp => exact absurd hp hnp
  | inr hq  => exact hq

-- 反向證明：對應 Curry–Howard 同構的 Lambda 版（不依賴公理）
theorem imp_of_not_or_lambda {p q : Prop} : ¬p ∨ q → (p → q) :=
  fun h hp => match h with
    | Or.inl hnp => absurd hp hnp
    | Or.inr hq  => hq

-- 正向證明：非構造性證明，依賴排中律公理 Ex.em
theorem not_or_of_imp {p q : Prop} (h : p → q) : ¬p ∨ q := by
  cases em p with
  | inl hp  => exact Or.inr (h hp)
  | inr hnp => exact Or.inl hnp

-- 合併為雙向等價：因包含正向證明，故依賴 Ex.em
theorem imp_iff_not_or {p q : Prop} : (p → q) ↔ ¬p ∨ q :=
  ⟨not_or_of_imp, imp_of_not_or⟩

-- 檢查各自依賴的公理（depends on axioms）
#print axioms imp_of_not_or   -- does not depend on any axioms
#print axioms not_or_of_imp   -- depends on axioms: [Ex.em]
#print axioms imp_iff_not_or  -- depends on axioms: [Ex.em]

end Ex

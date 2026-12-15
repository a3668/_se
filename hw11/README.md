# hw11：用 Lean 與 minilib 學數學證明

## 環境

- Lean `v4.36.0`，使用 VS Code 的 Lean 4 擴充套件
- [lean-minilib](https://github.com/ccc-lean/lean-minilib)：精簡版數學函式庫，不依賴 Mathlib
- 先執行 `lake build` 編譯整個函式庫，再打開 `Minilib/Logic.lean`，把游標逐行移動，看右側 Infoview 的變化

## Infoview 怎麼讀

```
p : Prop            ← ⊢ 上方：目前手上已有的東西（前提、假設）
h : ¬p → False
⊢ p                 ← ⊢ 後面：還要證明的目標
```

寫證明就是一步步用 tactic 改變這個畫面，直到目標全部消失，Infoview 顯示 **`No goals`**。

我看了 `Minilib/Logic.lean` 裡的三個定理，它們是一路疊起來的：先用公理證出反證法，再用反證法證出雙重否定消去。第三個 Russell 悖論則完全不用公理。

---

## 1. 反證法 `by_contra`

```lean
axiom em (p : Prop) : p ∨ ¬ p

theorem by_contra {p : Prop} (h : ¬ p → False) : p := by
  cases em p with
  | inl hp => exact hp
  | inr hnp => exact absurd hnp h
```

**證明什麼**：如果「p 不成立」會推出矛盾（`False`），那 p 就成立。這就是數學上常用的反證法。

**每一步在做什麼**：

| 行 | 做什麼 |
|---|---|
| `cases em p with` | 拿出排中律 `em p`：p 要嘛成立、要嘛不成立。分成兩種情況處理 |
| `inl hp => exact hp` | 情況一：p 成立，手上的 `hp : p` 就是答案，直接交出去 |
| `inr hnp => exact absurd hnp h` | 情況二：p 不成立（`hnp : ¬p`），但已知 `h` 說「¬p 會導出矛盾」，矛盾可以推出任何東西，當然也能推出 p |

兩種情況都證完，所以不管怎樣 p 都成立。

開始時要證 `p`：

![by_contra 開始](hw11-pic/by_contra-start.png)

證完後顯示 `No goals`：

![by_contra 完成](hw11-pic/by_contra-done.png)

**注意**：這裡用到了 `em`，它是 `axiom`（公理），Lean 不要求證明，直接接受。這是整個 `Minilib.Logic` 唯一的公理。反證法要成立，必須先相信排中律。

---

## 2. 雙重否定消去 `dne`

```lean
theorem dne {p : Prop} (h : ¬ ¬ p) : p := by
  refine by_contra fun hn => h ?_
  exact fun hp => hn hp
```

**證明什麼**：「p 不成立」是不成立的，所以 p 成立。

**每一步在做什麼**：

| 行 | 做什麼 |
|---|---|
| `refine by_contra fun hn => h ?_` | 直接使用上面證好的 `by_contra`。假設 `hn : ¬p`，再用 `h : ¬¬p` 推出矛盾。`h` 需要一個 `¬p` 才能推出矛盾，這個位置先用 `?_` 留空，之後再補 |
| `exact fun hp => hn hp` | 補上 `?_`：要給出 `¬p`，也就是「從 p 推出矛盾」。手上的 `hn` 正好就是 |

這個證明的重點是**定理可以重複使用**：證好的 `by_contra` 就像一個函數，`dne` 直接呼叫它，不用再處理一次排中律。

開始時已知 `h : ¬¬p`，要證 `p`：

![dne 開始](hw11-pic/dne-start.png)

證完後顯示 `No goals`：

![dne 完成](hw11-pic/dne-done.png)

---

## 3. Russell 悖論 `russell`

```lean
theorem russell {α : Type} (r : α → α → Prop) : ¬ ∃ s, ∀ x, r x s ↔ ¬ r x x := by
  intro ⟨s, hs⟩
  have h := hs s
  have hn : ¬ r s s := fun hr => h.mp hr hr
  exact hn (h.mpr hn)
```

**證明什麼**：對任何關係 `r`，**不存在**一個 `s`，讓「x 和 s 有關係」恰好等於「x 和自己沒關係」。

這是「理髮師悖論」的一般形式。把 `r x s` 讀成「s 幫 x 理髮」，定理就是說：不可能有一位理髮師，剛好幫所有「不幫自己理髮的人」理髮。

**每一步在做什麼**：

| 行 | 做什麼 |
|---|---|
| `intro ⟨s, hs⟩` | 要證「不存在」，就先假設它存在：有這樣的 `s`，以及它的性質 `hs : ∀ x, r x s ↔ ¬r x x`。目標變成推出矛盾 `False` |
| `have h := hs s` | 關鍵一步：把 `x` 代成 `s` 自己，得到 `h : r s s ↔ ¬r s s`，也就是「s 和自己有關係，若且唯若 s 和自己沒關係」 |
| `have hn : ¬ r s s := ...` | 如果 `r s s` 成立，透過 `h` 往右推得到 `¬r s s`，和自己矛盾。所以 `r s s` 不成立 |
| `exact hn (h.mpr hn)` | 但有了 `¬r s s`，透過 `h` 往左推又得到 `r s s`。兩者撞在一起，得到 `False` |

這個證明**沒有用到排中律**，只用到 `↔` 的兩個方向（`h.mp` 往右、`h.mpr` 往左），所以它在不相信排中律的邏輯裡也成立。

開始時的目標：

![russell 開始](hw11-pic/russell-start.png)

證完後顯示 `No goals`：

![russell 完成](hw11-pic/russell-done.png)

---

## 為什麼這樣就算證明完畢

### 1. 畫面上的訊號

- Infoview 顯示 **`No goals`**：所有要證的目標都處理完了
- Messages 出現 **`Goals accomplished!`**
- 編輯器左邊行號旁出現 **✓✓**，代表這個定理通過檢查

### 2. 背後的原因：命題就是型別，證明就是程式

Lean 的底層是「有型別的 lambda calculus」，它把數學對應到程式（Curry–Howard 對應）：

| 數學 | Lean |
|---|---|
| 命題 `p` | 一個型別 |
| `p` 的證明 | 一個型別是 `p` 的值 |
| `p → q` | 函數：輸入 `p` 的證明，輸出 `q` 的證明 |
| `¬p` | `p → False`：從 `p` 推出矛盾的函數 |
| `p ∧ q` | 一對值：`p` 的證明和 `q` 的證明 |

所以「證明 p」就是「寫出一個型別為 `p` 的程式」。例如逆否命題在 minilib 裡直接寫成一個 lambda 函數：

```lean
theorem contraposition {p q : Prop} (h : p → q) : ¬ q → ¬ p :=
  fun hnq hp => hnq (h hp)
```

給我 `¬q`（`hnq`）和 `p`（`hp`），先用 `h` 把 `p` 變成 `q`，再交給 `hnq` 得到矛盾。整個證明就是一行程式。

`by` 後面的 tactic（`intro`、`have`、`exact`、`cases`）只是幫我們一步步組出這個程式的工具。

### 3. 最後由 kernel 檢查

tactic 組出程式後，Lean 的 **kernel**（一個很小的型別檢查器）會檢查這個程式的型別，是不是真的就是定理寫的命題。只要型別對得上，證明就成立。就算 tactic 本身寫錯，也騙不過 kernel，因為最後被檢查的是組出來的程式，不是 tactic。

### 4. 沒有作弊

- **沒有 `sorry`**：`sorry` 是 Lean 的「先跳過不證」，用了會出現警告，而且不算證明。這三個定理都沒有用。
- **公理是公開的**：不用證明就被接受的只有 `axiom`。`Minilib.Logic` 只有一條 `em`（排中律），`by_contra` 和 `dne` 依賴它，`russell` 不依賴。可以用 `#print axioms 定理名` 查看任一個定理用到哪些公理。minilib 也在 CI 中對每個定理做公理稽核，出現 `sorry` 或未列出的公理就會失敗。

所以「證明完畢」的意思是：**在只承認少數公開公理的前提下，kernel 確認我們寫出的程式，型別恰好就是要證的命題。**

-- 演算法題庫
-- 題目整理自歷屆考古題,不含校名與年份;標準答案與詳解為另外撰寫
-- 附圖以 ```graph 等程式碼區塊描述,網站即時畫成 SVG

INSERT INTO courses (id, slug, name, description, sort_order) VALUES
(3, 'alg', '演算法', '演算法課程考古題,含選擇、是非與問答題。', 3);

INSERT INTO chapters (id, course_id, title, sort_order) VALUES
(4, 3, 'Ch1：Time Complexity', 1),
(5, 3, 'Ch2：Recurrence', 2),
(6, 3, 'Ch3：Dynamic Programming', 3),
(7, 3, 'Ch4：Graph Algorithm', 4),
(8, 3, 'Ch5：Computational Geometry', 5),
(9, 3, 'Ch6：NP-complete', 6);

INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 1, 'truefalse', '$\log n$ is in $O(n^{0.1})$.', '對。任何多項式 $n^{\varepsilon}$（$\varepsilon > 0$）最後都會超過 $\log n$：

$$\lim_{n\to\infty} \frac{\log n}{n^{0.1}} = 0$$

所以 $\log n = o(n^{0.1})$，當然也是 $O(n^{0.1})$。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 2, 'truefalse', '$n! + n^n$ is in $\Theta(n^n)$.', '對。$n! = n(n-1)\cdots 1 \le n^n$，所以

$$n^n \le n! + n^n \le 2n^n$$

上下界都是 $n^n$ 的常數倍，因此是 $\Theta(n^n)$。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 3, 'truefalse', '$2^n + n^n$ is in $\Theta(2^n)$.', '錯。$n^n$ 成長得比 $2^n$ 快很多：$\dfrac{n^n}{2^n} = \left(\dfrac{n}{2}\right)^n \to \infty$，所以 $2^n + n^n = \Theta(n^n)$，不是 $\Theta(2^n)$。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 4, 'truefalse', '$n!$ is in $\Omega(2^n)$.', '對。$n \ge 4$ 時 $n! \ge 2^n$（$4! = 24 \ge 16$，之後每多乘一個 $k \ge 5$ 都比乘 2 大），所以 $n! = \Omega(2^n)$。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 5, 'truefalse', '$2^n$ is in $O(n^{100})$.', '錯。指數函數成長得比任何多項式快：$\lim_{n\to\infty} \dfrac{n^{100}}{2^n} = 0$，所以 $2^n = \omega(n^{100})$，不可能是 $O(n^{100})$。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 6, 'truefalse', '$n \log n$ is in $\Omega(n^2)$.', '錯。$\dfrac{n \log n}{n^2} = \dfrac{\log n}{n} \to 0$，所以 $n\log n = o(n^2)$，不是 $\Omega(n^2)$。正確的寫法是 $n \log n = O(n^2)$。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 7, 'choice', 'Let $f(n)$ and $g(n)$ be positive functions. Notation: $\lg n = \log n = \log_2 n$. Which one of the following statements is not correct?

(a) $f(n) = O(g(n))$ implies $\lg(f(n)) = O(\lg(g(n)))$, where $\lg(g(n)) \ge 1$ and $f(n) \ge 1$ for all sufficiently large $n$.
(b) $f(n) = O(g(n))$ implies $2^{f(n)} = O(2^{g(n)})$
(c) $f(n) + o(f(n)) = \Theta(f(n))$
(d) $[\log(\log n)]! = O(n)$
(e) If $\log f(n) = \Theta(\log n)$, then $f(n)$ is polynomially bounded.', '答案是 (b)。

- (a) 對：$f(n) \le c\,g(n)$ 取 log 得 $\lg f(n) \le \lg c + \lg g(n) \le (\lg c + 1)\lg g(n)$（因為 $\lg g(n) \ge 1$）。
- (b) 錯：取 $f(n) = 2n$、$g(n) = n$，$f = O(g)$，但 $2^{2n} = 4^n$ 不是 $O(2^n)$。常數倍放到指數上就變成多項式倍。
- (c) 對：$o(f(n))$ 最後會小於 $f(n)$ 的任何常數倍，所以總和介於 $f(n)$ 和 $2f(n)$ 之間。
- (d) 對：令 $m = \lg\lg n$，$m! \le m^m = 2^{m \lg m} = 2^{\lg\lg n \cdot \lg\lg\lg n}$，而 $\lg\lg n \cdot \lg\lg\lg n = o(\lg n)$，所以 $m! = o(n)$。
- (e) 對：$\log f(n) \le c \log n$ 代表 $f(n) \le n^c$，也就是被多項式限制住。', 'B');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 8, 'essay', 'Given a sequence of $n$ numbers, what is the lower bound of sorting algorithms using comparison and exchange operations?', '下界是 $\Omega(n \log n)$。

用 decision tree 證明：

1. 只用比較的排序演算法可以畫成一棵二元的 decision tree，每個內部節點是一次比較，每片葉子是一種輸出順序。
2. $n$ 個數有 $n!$ 種排列，每一種都必須對應到某片葉子，所以葉子至少 $n!$ 片。
3. 高度 $h$ 的二元樹最多 $2^h$ 片葉子，因此 $2^h \ge n!$，

$$h \ge \lg(n!) = \Theta(n \lg n)$$

（由 Stirling 公式，或 $n! \ge (n/2)^{n/2}$。）最壞情況的比較次數就是樹高，所以任何比較排序在最壞情況下都需要 $\Omega(n\log n)$ 次比較。Merge sort、heap sort 達到這個下界。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 9, 'truefalse', 'If $f(n) \in \Omega(g(n))$ and $g(n) \in O(f(n))$, then $f(n) \in \Theta(g(n))$.', '錯。$f(n) \in \Omega(g(n))$ 和 $g(n) \in O(f(n))$ 其實是**同一件事**（都是 $f \ge c\,g$），只有下界，沒有上界。

反例：$f(n) = n^2$、$g(n) = n$，兩個條件都成立，但 $n^2 \notin \Theta(n)$。要 $\Theta$ 還需要 $f(n) \in O(g(n))$。', 'F');
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (1, 4, 10, 'Let $A$ be an array of integers. Consider the following algorithms.

```text
Algorithm 1: P(A, p, r)
1   index = Random(p, r);
2   exchange A[index] with A[r];
3   x = A[r];
4   i = p − 1;
5   for j = p to r − 1 do
6       if A[j] ≤ x then
7           i = i + 1;
8           exchange A[i] with A[j];
9       end
10  end
11  exchange(A[i + 1], A[r]);
12  return i + 1;

Algorithm 2: Q(A, p, r)
1   if p < r then
2       repeat
3           q = P(A, p, r);
4       until the larger part is at most 2 / 3 of the subarray A[p..r];
5       Q(A, p, q − 1);
6       Q(A, q + 1, r);
7   end
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (4, 10, 'choice', 'Algorithm $Q$ has running time \_\_\_\_ in the average case (as close as possible).

(a) $O(\log n)$
(b) $O(n)$
(c) $O(n \log n)$
(d) $O(n^2)$
(e) $O(\log^2 n)$', '答案是 (c) $O(n\log n)$。

每次 partition 花 $O(n)$。repeat 迴圈平均只要做常數次（見下一小題，平均 3 次），所以每層平均仍是 $O(n)$。而且保證較大的一邊不超過 $2/3$，遞迴式為

$$T(n) \le T(n/3) + T(2n/3) + O(n) = O(n \log n)$$', 'C', 1, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (4, 10, 'choice', 'What is the probability that the repeat loop (lines 2-4) of Algorithm $Q$ is executed exactly once?

(a) 1 / 2
(b) 1 / 4
(c) 1 / 3
(d) 2 / 3
(e) 3 / 4', '答案是 (c) 1/3。

pivot 是隨機選的。要讓較大的一邊不超過 $2/3$，pivot 的名次必須落在中間 $1/3$（介於 $n/3$ 和 $2n/3$ 之間）。這件事發生的機率約為 $1/3$，也就是迴圈第一次就成功、只執行一次的機率。', 'C', 1, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (4, 10, 'choice', 'What is the average number of iterations that the repeat loop (lines 2-4) of Algorithm $Q$ is executed?

(a) 2
(b) 3
(c) 4
(d) 1.5
(e) 2.5', '答案是 (b) 3。

每次成功的機率是 $p = 1/3$，各次互相獨立，執行次數是幾何分布，期望值為

$$E = \frac{1}{p} = 3$$', 'B', 1, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 11, 'essay', 'Describe an $O(n \log n)$-time algorithm that, given a set $S$ of $n$ integers and another integer $x$, determines whether or not there exist two elements in $S$ whose sums is exactly $x$.', '**先排序，再用兩個指標往中間夾。**

1. 用 merge sort 把 $S$ 排序成 $a_1 \le a_2 \le \cdots \le a_n$，花 $O(n \log n)$。
2. 令 $i = 1$、$j = n$。當 $i < j$ 時：
   - 若 $a_i + a_j = x$，回答「存在」。
   - 若 $a_i + a_j < x$，總和太小，$i \gets i + 1$。
   - 若 $a_i + a_j > x$，總和太大，$j \gets j - 1$。
3. 指標交會仍找不到，回答「不存在」。

第 2 步每次移動一個指標，最多 $n$ 次，花 $O(n)$。總時間 $O(n \log n)$。

**正確性**：若 $a_i + a_j < x$，$a_i$ 和任何 $a_k$（$k \le j$）相加都不會超過 $a_i + a_j$，所以 $a_i$ 不可能是答案的一部分，可以丟掉；$> x$ 時同理丟掉 $a_j$。

另一個做法：排序後，對每個 $a_i$ 用 binary search 找 $x - a_i$，同樣是 $O(n \log n)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (4, 12, 'essay', 'Design an algorithm for the following task.

Input: a linked list.

Task: determine whether the linked list contains a cycle.

For example, the following linked list contains a cycle.

```graph
node _1 0 0 ""
node _2 1.6 0 ""
node _3 3.2 0 ""
node _4 4.8 0 ""
node _5 6.4 0 ""
_1 -> _2
_2 -> _3
_3 -> _4
_4 -> _5
_5 -> _1 bend=0.18
```', '用 **Floyd 的龜兔賽跑法**（兩個速度不同的指標），$O(n)$ 時間、$O(1)$ 額外空間。

```text
HAS-CYCLE(head)
    slow = head
    fast = head
    while fast ≠ NIL and fast.next ≠ NIL
        slow = slow.next          // 走一步
        fast = fast.next.next     // 走兩步
        if slow == fast
            return TRUE
    return FALSE
```

**正確性**：

- 沒有 cycle：`fast` 會先走到 NIL，回傳 FALSE。
- 有 cycle：兩個指標都進入 cycle 後，`fast` 每一步比 `slow` 多走一格，兩者距離每次減 1，最多繞一圈內就會相遇，回傳 TRUE。

**時間**：`slow` 進入 cycle 前最多走 $n$ 步，進入後最多再走一圈，總共 $O(n)$。

另一個做法是用 hash set 記錄走過的節點，遇到重複就有 cycle，時間 $O(n)$ 但需要 $O(n)$ 額外空間。', NULL);

INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 1, 'choice', '$T(n) = T(n/3) + T(2n/3) + n$

(a) $\Theta(\lg n)$
(b) $\Theta(n)$
(c) $\Theta(n \lg n)$
(d) $\Theta(n^2)$
(e) None of the above', '答案是 (c) $\Theta(n \lg n)$。

畫遞迴樹：每一層的工作量加起來都是 $n$（$n/3 + 2n/3 = n$）。

- 最短的路徑一直走 $n/3$，深度 $\log_3 n$；
- 最長的路徑一直走 $2n/3$，深度 $\log_{3/2} n$。

兩者都是 $\Theta(\lg n)$ 層，每層 $\Theta(n)$（只有底部幾層不滿），所以 $T(n) = \Theta(n \lg n)$。', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 2, 'choice', '$T(n) = 25 \cdot T(n/5) + n^4 \lg n$

(a) $\Theta(n)$
(b) $\Theta(n^2)$
(c) $\Theta(n^2 \lg n)$
(d) $\Theta(n^4 \lg n)$
(e) None of the above', '答案是 (d) $\Theta(n^4 \lg n)$。

$a = 25$、$b = 5$，$n^{\log_b a} = n^{\log_5 25} = n^2$。$f(n) = n^4 \lg n = \Omega(n^{2+\varepsilon})$，而且 regularity condition 成立：

$$25 \cdot f(n/5) = 25 \cdot \frac{n^4}{625}\lg\frac{n}{5} \le \frac{1}{25} n^4 \lg n$$

屬於 Master theorem case 3，$T(n) = \Theta(f(n)) = \Theta(n^4 \lg n)$。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 3, 'choice', '$T(n) = 4 \cdot T(n/3) + n^{\log_3 4}$

(a) $\Theta(\lg n)$
(b) $\Theta(n)$
(c) $\Theta(n^{\log_3 4})$
(d) $\Theta(n^{\log_3 4} \lg n)$
(e) None of the above', '答案是 (d) $\Theta(n^{\log_3 4} \lg n)$。

$n^{\log_b a} = n^{\log_3 4}$，和 $f(n)$ 同階，屬於 Master theorem case 2：每一層的工作量都是 $n^{\log_3 4}$，共 $\log_3 n$ 層，所以多乘一個 $\lg n$。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 4, 'choice', '$T(n) = 2 \cdot T(n/2) + (n / \lg n)$

(a) $\Theta(\lg n)$
(b) $\Theta(n)$
(c) $\Theta(n \lg\lg n)$
(d) $\Theta(n \lg n)$
(e) None of the above', '答案是 (c) $\Theta(n \lg\lg n)$。

$n^{\log_2 2} = n$，$f(n) = n/\lg n$ 比 $n$ 小，但只小了一個 $\lg n$ 因子，不是多項式倍，Master theorem 不適用，直接展開遞迴樹：

第 $i$ 層有 $2^i$ 個子問題，每個大小 $n/2^i$，工作量合計

$$2^i \cdot \frac{n/2^i}{\lg(n/2^i)} = \frac{n}{\lg n - i}$$

對 $i = 0$ 到 $\lg n - 1$ 加總：

$$\sum_{i=0}^{\lg n - 1} \frac{n}{\lg n - i} = n \sum_{k=1}^{\lg n} \frac{1}{k} = n \cdot H_{\lg n} = \Theta(n \lg\lg n)$$', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 5, 'essay', 'Give asymptotically upper (big $O$) bounds for $T(n)$ in each of the following recurrences, where we assume that $T(n)$ is constant for small $n$. Make your bounds as tight as possible, and justify your answer.

(a) $T(n) = 2T(\sqrt{n}) + \lg n$

(b) $T(n) = T(n/2 + \sqrt{n}) + n$

(c) $T(n) = T(n-1) + 1/n$', '**(a)** $O(\lg n \lg\lg n)$

換變數：令 $m = \lg n$、$S(m) = T(2^m)$，得

$$S(m) = 2S(m/2) + m$$

由 Master theorem case 2，$S(m) = \Theta(m \lg m)$，所以 $T(n) = \Theta(\lg n \lg\lg n)$。

**(b)** $O(n)$

$n$ 夠大時 $\sqrt{n} \le n/4$，所以 $n/2 + \sqrt{n} \le 3n/4$，

$$T(n) \le T(3n/4) + n \le n\left(1 + \tfrac34 + (\tfrac34)^2 + \cdots\right) = 4n$$

又 $T(n) \ge n$，所以 $T(n) = \Theta(n)$。

**(c)** $O(\lg n)$

展開：

$$T(n) = T(1) + \sum_{k=2}^{n} \frac{1}{k} = \Theta(H_n) = \Theta(\lg n)$$', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 6, 'essay', 'Give tight asymptotic bounds for the following recurrences. You need not justify your answers.

(a) $T(n) = \begin{cases} 3T(n/8) + \sqrt{n} & \text{if } n > 1 \\ 1 & \text{if } n = 1, \end{cases}$

(b) $T(n) = \begin{cases} T(\sqrt{n}) + 1 & \text{if } n > 2 \\ 1 & \text{if } n \le 2, \end{cases}$

(c) $T(n) = \begin{cases} 8T(n/2) + \Theta(1) & \text{if } n^2 > M \\ M & \text{if } n^2 \le M, \end{cases}$ where $M$ is a variable independent from $n$.', '**(a)** $\Theta(n^{\log_8 3})$

$n^{\log_8 3} \approx n^{0.528}$，比 $\sqrt{n} = n^{0.5}$ 多項式地大，Master theorem case 1。

**(b)** $\Theta(\lg\lg n)$

每次開根號，$n \to n^{1/2} \to n^{1/4} \to \cdots$，降到 2 需要 $\lg\lg n$ 次。

**(c)** $\Theta\!\left(\dfrac{n^3}{\sqrt{M}}\right)$（當 $n^2 > M$）

遞迴在子問題大小降到 $\sqrt{M}$ 時停止，深度 $\lg(n/\sqrt{M})$，葉子數為

$$8^{\lg(n/\sqrt M)} = \left(\frac{n}{\sqrt M}\right)^3$$

每片葉子花 $M$，合計 $\dfrac{n^3}{M^{3/2}} \cdot M = \dfrac{n^3}{\sqrt M}$；內部節點只有 $\Theta((n/\sqrt M)^3)$ 個、各花 $\Theta(1)$，不影響結果。（$n^2 \le M$ 時直接是 $M$。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 7, 'truefalse', 'True or false. If the statement is false, correct the wrong part.

The solution of $T(n) = 8T(n/2) + \theta(n^2\sqrt{n})$ is $\theta(n^3)$.', '對。$n^{\log_2 8} = n^3$，$f(n) = n^{2.5} = O(n^{3-\varepsilon})$（取 $\varepsilon = 0.5$），屬於 Master theorem case 1，$T(n) = \Theta(n^3)$。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 8, 'essay', 'Use Master theorem to solve the recurrence $T(n) = 3T(2n/3) + O(1)$.', '$a = 3$、$b = 3/2$，

$$n^{\log_b a} = n^{\log_{3/2} 3} \approx n^{2.71}$$

$f(n) = O(1) = O(n^{\log_{3/2}3 - \varepsilon})$，屬於 case 1，

$$T(n) = \Theta(n^{\log_{3/2} 3})$$

（這就是 Stooge sort 的時間複雜度。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 9, 'essay', 'Give the tight asymptotic bound of the following recurrence: $T(n) = 2T(n/2) + n$.', '$T(n) = \Theta(n \lg n)$。

$a = 2$、$b = 2$，$n^{\log_2 2} = n = \Theta(f(n))$，Master theorem case 2。遞迴樹每層合計 $n$，共 $\lg n$ 層（merge sort 的遞迴式）。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 10, 'essay', 'Use Master theorem to solve the recurrence $T(n) = T(2n/3) + 1$.', '$T(n) = \Theta(\lg n)$。

$a = 1$、$b = 3/2$，$n^{\log_{3/2} 1} = n^0 = 1 = \Theta(f(n))$，Master theorem case 2：

$$T(n) = \Theta(n^0 \lg n) = \Theta(\lg n)$$', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 11, 'essay', 'The recurrence $T(n) = 7T\left(\dfrac{n}{2}\right) + n^2$ describes the running time of an algorithm $A$. A competing algorithm $A''$ has a running time of $T''(n) = aT''\left(\dfrac{n}{4}\right) + n^2$. What is the largest integer value for $a$ such that $A''$ is asymptotically faster than $A$?', '答案是 $a = 48$。

- $A$：$n^{\log_2 7} \approx n^{2.81}$ 大於 $n^2$，case 1，$T(n) = \Theta(n^{\lg 7})$。
- $A''$：若 $a > 16$，$n^{\log_4 a} > n^2$，$T''(n) = \Theta(n^{\log_4 a})$。

要 $A''$ 比較快，需要

$$\log_4 a < \lg 7 \iff a < 4^{\lg 7} = (2^{\lg 7})^2 = 49$$

$a = 49$ 時兩者同階，所以最大的整數是 $48$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 12, 'essay', 'In each of the following, $f : Z^+ \to R$. Solve for $f(n)$ relative to the given set $S$, and determine the appropriate "big-Oh" form for $f$ on $S$.

(a) $f(1) = 5$, $f(n) = 6f\left(\dfrac{n}{3}\right) + 6$, $n = 3, 9, 27, \ldots$, $S = \{3^i \mid i \in N\}$.', '令 $n = 3^i$、$a_i = f(3^i)$，得 $a_i = 6a_{i-1} + 6$，$a_0 = 5$。

兩邊加 $\tfrac65$：$a_i + \tfrac65 = 6\left(a_{i-1} + \tfrac65\right)$，所以

$$a_i = \left(5 + \tfrac65\right)6^i - \tfrac65 = \frac{31}{5}\cdot 6^i - \frac65$$

因為 $6^i = 6^{\log_3 n} = n^{\log_3 6}$，

$$f(n) = \frac{31}{5} n^{\log_3 6} - \frac{6}{5}, \qquad f(n) \in O(n^{\log_3 6}) \approx O(n^{1.63})$$

驗算：$f(3) = 6 \cdot 5 + 6 = 36$，公式 $\tfrac{31}{5}\cdot 6 - \tfrac65 = 36$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 13, 'essay', 'A divide-and-conquer algorithm solves a problem directly if the problem is small. If the problem is large, it is first divided into two or more parts called subproblems. Each subproblem is then recursively solved (**conquered**) in the same manner. Afterwards, the solutions to the subproblems are combined (merged) into a solution to the original problem. The merge sort algorithm is a well-known example following the divide-and-conquer paradigm. The key operation of the merge sort algorithm is the merging of two sorted sequences. To perform the merging, we use an auxiliary procedure MERGE($A$, $p$, $q$, $r$), where A is an array and $p$, $q$, and $r$ are indices numbering elements of the array such that $p \le q < r$. The procedure assumes that the subarrays $A[p..q]$ and $A[q+1..r]$ are in sorted order. It merges them to form a single sorted subarray that replaces the current subarray $A[p..r]$. The pseudo code of the MERGE operation is shown below. Based on the operation, we can design the merge sort algorithm easily.

(a) Write a detailed divide-and-conquer merge sort algorithm using the MERGE operation. Note that the algorithm MUST include well-described input and output.

(b) Analyze the time complexity of the merge sort algorithm with the big-O notation.

```text
MERGE(A, p, q, r)
Input:
    A: an array of elements;
    p, q, r: indices of A, where p ≤ q < r, and the subarrays A[p..q] and A[q+1..r] are in sorted order
    (from small to large)
Output:
    A: an array of elements, where the subarray A[p..r] is an sorted order (from small to large)
1.  n1 ← q − p + 1
2.  n2 ← r − q
3   create arrays L[1..n1 + 1] and R[1..n2 + 1]
4   for i ← 1 to n1
5       do L[i] ← A[p + i − 1]
6   for j ← 1 to n2
7       do R[j] ← A[q + j]
8   L[n1 + 1] ← ∞
9   R[n2 + 1] ← ∞
10  i ← 1
11  j ← 1
12  for k ← p to r
13      do if L[i] ≤ R[j]
14          then A[k] ← L[i]
15              i ← i + 1
16          else A[k] ← R[j]
17              j ← j + 1
```', '**(a)**

```text
MERGE-SORT(A, p, r)
Input:
    A: an array of elements;
    p, r: indices of A (p ≤ r), the range to be sorted
Output:
    A: the subarray A[p..r] is in sorted order (from small to large)
1   if p < r                         // 只有一個元素時已經排好
2       q ← ⌊(p + r) / 2⌋            // divide:從中間切開
3       MERGE-SORT(A, p, q)          // conquer:排左半
4       MERGE-SORT(A, q + 1, r)      // conquer:排右半
5       MERGE(A, p, q, r)            // combine:合併兩個排好的半邊
```

排序整個陣列時呼叫 `MERGE-SORT(A, 1, n)`。

**(b)** MERGE 掃過 $r - p + 1$ 個元素，花 $\Theta(n)$。遞迴式為

$$T(n) = 2T(n/2) + \Theta(n), \quad T(1) = \Theta(1)$$

由 Master theorem case 2，$T(n) = \Theta(n \lg n)$，也就是 $O(n \log n)$；最好、最壞、平均都一樣。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 14, 'choice', 'Consider a variation of the towers of Hanoi problem. We no longer assume that all the disks are initially on one peg. They may be arbitrarily distributed among the three pegs, say pegs A, B, and C, as long as they are ordered in decreasing sizes on each peg. The purpose of the puzzle remains to move all disks to one specified peg, under the same constraints as the original problem, with as few moves as possible. We use array d[] to store such a distribution. For example, if d[1] = A, d[2] = C, d[3] = C, it means disc 1 (the disc of smallest size) is on peg A, and discs 2 and 3 are on peg C. If peg C is the destination peg, then only 1 move is needed. If peg A is the destination peg, then it needs 6 moves. Now, given d[1] = A, d[2] = C, d[3] = C, d[4] = B, d[5] = B, d[6] = A, how many moves are needed to move all 6 disks to peg C.

(a) 35
(b) 36
(c) 37
(d) 38
(e) 39', '答案是 (e) 39。

令 $f(k, T)$ 為把 disk $1..k$ 全部移到 peg $T$ 的最少步數，從最大的 disk 往下看：

- 若 disk $k$ 已經在 $T$：$f(k, T) = f(k-1, T)$。
- 否則先把 disk $1..k-1$ 全部移到第三根 peg $X$，移動 disk $k$，再把那 $k-1$ 個（此時已疊成一疊）移到 $T$：

$$f(k, T) = f(k-1, X) + 1 + (2^{k-1} - 1)$$

計算（$d = $ A, C, C, B, B, A）：

| 子問題 | disk $k$ 的位置 | 結果 |
|---|---|---|
| $f(1, \text{B})$ | A | $0 + 1 + 0 = 1$ |
| $f(2, \text{A})$ | C | $f(1,\text{B}) + 1 + 1 = 3$ |
| $f(3, \text{B})$ | C | $f(2,\text{A}) + 1 + 3 = 7$ |
| $f(4, \text{B})$ | B | $f(3,\text{B}) = 7$ |
| $f(5, \text{B})$ | B | $f(4,\text{B}) = 7$ |
| $f(6, \text{C})$ | A | $f(5,\text{B}) + 1 + 31 = 39$ |

（用題目的例子驗證：$d$ = A, C, C 移到 A 時，$f(2,\text{B}) + 1 + 3 = 2 + 1 + 3 = 6$，和題目相符。）', 'E');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 15, 'truefalse', 'For a $k$-bit binary counter that supports two operations: INCREMENT and DECREMENT, the worst-case amortized cost of randomly performing $n$ operations is $\Theta(nk)$. (Assume that each bit-flip costs 1 unit of time, and that the value of the counter is always positive and never exceeds $2^k - 1$.)', '對。只有 INCREMENT 時攤銷成本是 $O(1)$，但同時支援 DECREMENT 就不成立了。

最壞的情況：計數器停在 $0111\cdots1$，交替執行 INCREMENT 和 DECREMENT：

$$0111\cdots1 \xrightarrow{\text{INC}} 1000\cdots0 \xrightarrow{\text{DEC}} 0111\cdots1 \xrightarrow{\text{INC}} \cdots$$

每次都翻轉 $k$ 個 bit，$n$ 次操作共 $\Theta(nk)$。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 16, 'essay', 'Stacks can be used to implement queues and deques.

(1) Describe how to implement a queue using only two stacks. And then describe how to extend the way to implement a queue to implement a deque using the same two stacks.

(2) Use the accounting method to prove the amortized time complexity of a sequence of $n$ queue operations (implemented with stacks) is $O(n)$. Show your derivation.

(3) Prove or disprove that the amortized time complexity of a sequence of $n$ deque operations (implemented with stacks) is also $O(n)$. Show your derivation.', '**(1)** 用兩個 stack：$S_{in}$ 負責放入、$S_{out}$ 負責取出。

- ENQUEUE($x$)：push 到 $S_{in}$。
- DEQUEUE：若 $S_{out}$ 是空的，先把 $S_{in}$ 的元素全部 pop 出來、依序 push 進 $S_{out}$（順序反轉），再從 $S_{out}$ pop。

擴充成 deque：$S_{in}$ 的頂端當作 deque 的尾端，$S_{out}$ 的頂端當作 deque 的前端。

- push front / pop front：對 $S_{out}$ 操作；
- push back / pop back：對 $S_{in}$ 操作；
- 要 pop 的那一邊是空的時候，把另一個 stack 的元素全部倒過來。

**(2)** Accounting method：每次 ENQUEUE 收 3 元。

- 1 元付 push 進 $S_{in}$；
- 存 2 元在這個元素上，之後付它從 $S_{in}$ pop 出來、再 push 進 $S_{out}$ 的成本。

DEQUEUE 收 1 元，付從 $S_{out}$ pop 的成本；搬移時每個元素自己帶著存款，不用另外收錢。每個元素最多被搬一次，存款永遠不會是負的，所以 $n$ 次操作的總成本不超過 $3n$，為 $O(n)$。

**(3)** 不成立（用 (1) 的方式，每次把整個 stack 倒過來）。

反例：先放入 $n/2$ 個元素，全部在 $S_{in}$。之後交替執行 pop front、pop back：

- pop front：$S_{out}$ 空，把 $S_{in}$ 的 $m$ 個元素全部搬到 $S_{out}$，花 $\Theta(m)$；
- pop back：$S_{in}$ 空，又把 $S_{out}$ 剩下的全部搬回來，花 $\Theta(m)$。

每次操作都搬 $\Theta(m)$ 個元素，總成本為

$$\sum_{m=1}^{n/2} \Theta(m) = \Theta(n^2)$$

所以 $n$ 次 deque 操作不是 $O(n)$。（改成每次只搬一半元素、另一半留在原 stack，就能讓攤銷成本回到 $O(1)$。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 17, 'choice', 'Below is the Maximum Contiguous Subsequence Sum Dynamic Programming (MCSSDP) algorithm returning the all-element sum of a **non-empty** contiguous subsequence $S''$ of a given sequences $S$ such that the sum is maximum, where $S = \{s_1, \ldots, s_n\}$, $n > 0$, is a sequence of positive or negative integers. Choose all items that all together allow $S''$ to be an **empty** subsequence, whose sum is assumed to be 0.

```text
Algorithm MCSSDP
Input: a non-empty sequence S = {s1, …, sn}, n > 0, where si, 1 ≤ i ≤ n, is a positive or negative number
Output: the maximum all-element sum of a non-empty contiguous subsequences of S
1.  if all elements of S is negative then
2.      return max(s1, …, sn)
3.  m ← s1
4.  mcss ← m
5.  for i ← 2 to n do
6.      m ← max(m + si, si)
7.      mcss ← max(mcss, m)
8.  return mcss
```

(a) delete both line 1 and line 2
(b) replaces line 3 with $m \leftarrow \max(s_1, 0)$
(c) replaces line 6 with $m \leftarrow \max(m + s_i, 0)$
(d) replaces line 7 with $mcss \leftarrow \max(m + s_i, 0)$
(e) replaces line 7 with $mcss \leftarrow \max(m, s_i, 0)$', '答案是 (a)(b)(c)。

允許空序列時，$m$ 的意義變成「以 $s_i$ 結尾、可以是空的」最大和，所以要和 0 比較：

- (a) 全部是負數時應該回傳 0（選空序列），不能再回傳最大的負數，所以第 1、2 行要刪掉。
- (b) 初始值 $m \gets \max(s_1, 0)$；少了這一項，$n = 1$ 且 $s_1 < 0$ 時會回傳負數。
- (c) $m \gets \max(m + s_i, 0)$：接下去不划算時寧可從空序列重新開始。
- (d)(e) 都錯：第 7 行仍要保留 $mcss \gets \max(mcss, m)$，否則會丟掉之前找到的最大值。', 'ABC');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 18, 'essay', 'We define the maximum subarray of an array $A$ to be the nonempty, contiguous subarray of $A$ whose values have the largest sum. Fill in the blank (a), (b) in the following C++ function so that it returns the sum of the maximum subarray of the input array $A$ in $O(n)$ time. Note that $A$ is a length-$n$ array whose values are placed in $A[0], A[1], \ldots, A[n-1]$.

```cpp
int maxSubarray(int A[], int n) {
    for (int i = 1; i < n; ++i) {
        A[i] += A[i - 1]
    }
    int ans = A[0];
    int k = 0;
    for (int i = 0; i < n; ++i) {
        ans = max(ans, ___(a)___);
        k = min(k, ___(b)___);
    }
    return ans;
}
```', '- (a) `A[i] - k`
- (b) `A[i]`

第一個迴圈把 $A$ 改成 prefix sum：$A[i] = a_0 + \cdots + a_i$。子陣列 $a_{j+1..i}$ 的和是 $A[i] - A[j]$，所以以 $i$ 結尾的最大和，就是 $A[i]$ 減掉 $i$ 之前最小的 prefix sum。

$k$ 記錄目前為止最小的 prefix sum，初始值 0 代表「空的 prefix」（子陣列從 $a_0$ 開始）。先用 $A[i] - k$ 更新答案，再把 $A[i]$ 納入 $k$，順序保證子陣列至少有一個元素。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 19, 'essay', 'Suppose that you are offered an opportunity to invest in the X-Computing Corporation. You are allowed to buy one unit of stock only once and then sell it at a later date, buying and selling after the close of trading for the day. To compensate for this restriction, you are allowed to learn the future prices of the stock. The goal is to maximize the profit. For example, given the stock prices in the table below, the best strategy is to buy the stock on ''Day 8'' and sell it on ''Day 12'', where the profit is 43 (86 – 43)

| Day | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Price | 80 | 93 | 90 | 65 | 85 | 82 | 66 | 43 | 61 | 81 | 74 | 86 | 81 | 59 | 74 | 70 | 77 |

(a) Please describe the time complexity if we use a brute force approach.

(b) Please describe a dynamic programming approach that solves the problem. Analyze the time and space complexity.', '**(a)** 暴力法枚舉所有買進日 $i$ 與賣出日 $j > i$，共 $\binom{n}{2}$ 組，時間 $\Theta(n^2)$。

**(b)** 從左到右掃一次，記錄到目前為止的最低價：

$$\text{low}_j = \min(\text{low}_{j-1},\ p_j), \qquad \text{best}_j = \max(\text{best}_{j-1},\ p_j - \text{low}_{j-1})$$

$\text{best}_j$ 是前 $j$ 天內買賣一次的最大獲利，第 $j$ 天賣出時最好的買點就是之前的最低價。

```text
low ← p[1], best ← 0
for j ← 2 to n
    best ← max(best, p[j] − low)
    low  ← min(low, p[j])
return best
```

時間 $O(n)$；只需要保留前一天的 low 和 best，空間 $O(1)$。

以題目為例，第 8 天價格 43 成為最低價，第 12 天 $86 - 43 = 43$ 是最大獲利。

（另一個常見做法：把價格換成每日漲跌 $p_{j} - p_{j-1}$，問題就變成 maximum subarray，可以用 Kadane 演算法或 divide and conquer 解。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 20, 'essay', 'In 1969, Strassen published a divide-and-conquer algorithm for multiplying two $n \times n$ matrices $A$ and $B$ whose time complexity is better than that of "ordinary" method in terms of both multiplications and additions/subtractions. The following illustrates his method. Suppose we want the product $C$ of two $n \times n$ matrices, $A$ and $B$. Assuming that $n$ is a power of 2, first we divide each of the matrices $A$, $B$, $C$ into four submatrices as shown follows:

$$
\begin{bmatrix} c_{11} & c_{12} \\ c_{21} & c_{22} \end{bmatrix}
=
\begin{bmatrix} a_{11} & a_{12} \\ a_{21} & a_{22} \end{bmatrix}
\times
\begin{bmatrix} b_{11} & b_{12} \\ b_{21} & b_{22} \end{bmatrix}
$$

Strassen determined that if we let

$$
\begin{aligned}
m_1 &= (a_{11} + a_{22})(b_{11} + b_{22}) \\
m_2 &= (a_{21} + a_{22})b_{11} \\
m_3 &= a_{11}(b_{12} - b_{22}) \\
m_4 &= a_{22}(b_{21} - b_{11}) \\
m_5 &= (a_{11} + a_{12})b_{22} \\
m_6 &= (a_{21} - a_{11})(b_{11} + b_{12}) \\
m_7 &= (a_{12} - a_{22})(b_{21} + b_{22})
\end{aligned}
$$

The product $C$ is given by

$$
C = \begin{bmatrix} m_1 + m_4 - m_5 + m_7 & m_3 + m_5 \\ m_2 + m_4 & m_1 + m_3 - m_2 + m_6 \end{bmatrix}
$$

(a) Suppose that $n = 4$ and $A$, $B$ matrices below. Please show how to compute the matrix $m_1$ in the first step of Strassen''s method.

$$
A = \begin{bmatrix} 1 & 2 & 3 & 4 \\ 5 & 6 & 7 & 8 \\ 9 & 1 & 2 & 3 \\ 4 & 5 & 6 & 7 \end{bmatrix}
\qquad
B = \begin{bmatrix} 8 & 9 & 1 & 2 \\ 3 & 4 & 5 & 6 \\ 7 & 8 & 9 & 1 \\ 2 & 3 & 4 & 5 \end{bmatrix}
$$

(b) How many multiplications would be performed in finding the product of two $4 \times 4$ matrices using Strassen''s method?

(c) Write a recurrence equation for the time complexity of Strassen''s algorithm.

(d) Solve the recurrence equation in (c).

(e) Using the "ordinary" method for multiplying $4 \times 4$ matrices, how many multiplications of numbers will be needed?', '**(a)** 把 $4 \times 4$ 切成四個 $2 \times 2$：

$$A_{11} + A_{22} = \begin{bmatrix} 1 & 2 \\ 5 & 6 \end{bmatrix} + \begin{bmatrix} 2 & 3 \\ 6 & 7 \end{bmatrix} = \begin{bmatrix} 3 & 5 \\ 11 & 13 \end{bmatrix}$$

$$B_{11} + B_{22} = \begin{bmatrix} 8 & 9 \\ 3 & 4 \end{bmatrix} + \begin{bmatrix} 9 & 1 \\ 4 & 5 \end{bmatrix} = \begin{bmatrix} 17 & 10 \\ 7 & 9 \end{bmatrix}$$

$$m_1 = \begin{bmatrix} 3 & 5 \\ 11 & 13 \end{bmatrix}\begin{bmatrix} 17 & 10 \\ 7 & 9 \end{bmatrix} = \begin{bmatrix} 86 & 75 \\ 278 & 227 \end{bmatrix}$$

（這個 $2 \times 2$ 乘法本身也用 Strassen 的 7 次乘法來算，結果相同。）

**(b)** 49 次。第一層做 7 次 $2 \times 2$ 乘法，每次又用 7 次純量乘法，$7 \times 7 = 49$。

**(c)** $T(n) = 7T(n/2) + \Theta(n^2)$，$T(1) = \Theta(1)$。$\Theta(n^2)$ 是矩陣加減的成本。

**(d)** $n^{\log_2 7} \approx n^{2.81}$ 比 $n^2$ 多項式地大，Master theorem case 1：$T(n) = \Theta(n^{\lg 7}) \approx \Theta(n^{2.81})$。

**(e)** $4^3 = 64$ 次。結果的 16 個元素，每個是 4 個乘積的和。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 21, 'essay', 'The **selection problem** is: Given an array $a$ of $n$ random elements and an integer $k$, find the $k$th smallest element.

(a) Given an algorithm, which complexity is $O(n)$ in average case, to resolve the selection problem.

(b) Analyze the time complexity of the algorithm in average case.

(c) Trace the algorithm with the input array $a[1..14]$ = [7, 23, 11, 13, 29, 19, 21, 5, 43, 9, 37, 15, 25, 31] and $k = 9$.', '**(a)** Quickselect（randomized select）：

```text
SELECT(a, k)
    if |a| = 1 return a[1]
    pick a pivot x (隨機,或取第一個元素)
    L ← elements < x,  R ← elements > x
    if k ≤ |L|          return SELECT(L, k)
    else if k = |L| + 1 return x
    else                return SELECT(R, k − |L| − 1)
```

和 quicksort 一樣做 partition，但只往答案所在的一邊遞迴。

**(b)** pivot 隨機時，有 $1/2$ 的機率落在中間一半，這時剩下的部分最多 $3n/4$。平均約 2 次 partition 就能把大小縮到 $3/4$：

$$T(n) \le T(3n/4) + O(n) \implies T(n) = O(n)$$

（嚴格的推導：$E[T(n)] \le \frac{2}{n}\sum_{i=n/2}^{n-1} E[T(i)] + O(n)$，用代換法可證 $E[T(n)] \le cn$。）

**(c)** 以第一個元素為 pivot 追蹤：

1. pivot = 7，$L$ = [5]，$R$ = [23, 11, 13, 29, 19, 21, 43, 9, 37, 15, 25, 31]。pivot 是第 2 小，$k = 9 > 2$，到 $R$ 找第 $9 - 2 = 7$ 小。
2. pivot = 23，$L$ = [11, 13, 19, 21, 9, 15]（6 個），$R$ = [29, 43, 37, 25, 31]。pivot 是第 7 小，$k = 7$，找到答案。

第 9 小的元素是 **23**。（驗證：排序後為 5, 7, 9, 11, 13, 15, 19, 21, **23**, 25, …）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 22, 'essay', 'Please give the best asymptotic time for the problem shown below using the "big oh" notation. Just state the answer – you **do NOT** need to justify it.

Finding the median in an unsorted set of size $n$.', '$O(n)$。

用 median of medians（BFPRT）的 selection 演算法，最壞情況也是線性時間：

$$T(n) \le T(n/5) + T(7n/10) + O(n) = O(n)$$', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 23, 'essay', 'Given a sequence of $n$ numbers $\langle a_1, \ldots, a_n \rangle$, we say that two elements $a_i$ and $a_j$ form an inversion $(a_i, a_j)$ if $a_i > a_j$ and $i < j$. For example, the sequence $\langle 2, 4, 3, 1 \rangle$ has four inversions (2, 1), (4, 1), (3, 1), and (4, 3). Design an algorithm to calculate the number of inversions in $O(n \log n)$ time.', '修改 merge sort，在合併時順便數 inversion。

```text
SORT-COUNT(A)
    if |A| ≤ 1 return (A, 0)
    (L, x) ← SORT-COUNT(左半)
    (R, y) ← SORT-COUNT(右半)
    (A, z) ← MERGE-COUNT(L, R)
    return (A, x + y + z)

MERGE-COUNT(L, R)
    z ← 0
    合併時,每次從 R 取出元素 r 放到結果:
        L 中尚未取出的元素都比 r 大,而且位置都在 r 前面
        z ← z + (L 剩下的元素個數)
    return (合併結果, z)
```

inversion 分成三種：兩個都在左半（$x$）、兩個都在右半（$y$）、一左一右（$z$）。一左一右的部分在合併時計算：$L$、$R$ 都已排序，從 $R$ 取出 $r$ 時，$L$ 裡剩下的元素都大於 $r$，每一個都和 $r$ 形成一組 inversion。

合併仍是 $O(n)$，所以 $T(n) = 2T(n/2) + O(n) = O(n \log n)$。

例：$\langle 2, 4, 3, 1 \rangle$ 左半 $\langle 2,4 \rangle$ 有 0 組，右半 $\langle 3,1 \rangle$ 有 1 組；合併 $\langle 2,4 \rangle$ 和 $\langle 1,3 \rangle$：取 1 時左邊剩 2 個（+2），取 3 時左邊剩 1 個（+1），共 $0 + 1 + 3 = 4$ 組。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 24, 'essay', 'Describe briefly the Quicksort algorithm along with the time complexity. Show how Quicksort can be made to run in $O(n\lg n)$ time in the worst case.

Hint: Selection algorithm.', '**Quicksort**：選一個 pivot，把陣列 partition 成「小於 pivot」和「大於 pivot」兩部分，pivot 放到中間，再對兩部分遞迴排序。

- 平均時間 $O(n \lg n)$；
- 最壞時間 $O(n^2)$：每次 pivot 都是最大或最小，例如已排序的輸入選第一個元素當 pivot，$T(n) = T(n-1) + \Theta(n)$。

**最壞情況 $O(n \lg n)$ 的做法**：每次先用最壞線性時間的 selection 演算法（median of medians）在 $O(n)$ 時間找出**中位數**，拿它當 pivot。這樣兩邊各剩約 $n/2$ 個元素：

$$T(n) = 2T(n/2) + O(n) = O(n \lg n)$$

代價是常數變大，實務上通常還是用隨機 pivot。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 25, 'essay', 'Consider a two-position switch with two inputs and two outputs, as shown in Fig. A. In one position inputs 1 and 2 are connected to outputs 1 and 2, respectively. In the other position inputs 1 and 2 are connected to outputs 2 and 1, respectively. Using these switches and applying the divide and conquer technique, we can design a network with $n$ inputs and $n$ outputs which is capable of achieving any of the $n!$ possible permutations of the inputs, as shown in Fig. B.

```switch-network
```

(1) Find the number of switches used in the networks for $n = 8$.

(2) For general $n = 2^k$, find the number of switches used in the networks. (Write your answer in terms of $n$ and/or $k$. Give the exact number, NOT just the asymptotic big O order.)', '令 $S(n)$ 為 size $n$ 網路的 switch 數。左右各一排 $n/2$ 個 switch，中間是兩個 size $n/2$ 的網路；$n = 2$ 時只要 1 個 switch：

$$S(n) = 2S(n/2) + n, \qquad S(2) = 1$$

**(1)** $S(4) = 2 \cdot 1 + 4 = 6$，$S(8) = 2 \cdot 6 + 8 = 20$。

**(2)** 展開 $k - 1$ 層，每層貢獻 $n$，最底下是 $n/2$ 個 $S(2)$：

$$S(n) = (k-1)n + \frac{n}{2} = n\lg n - \frac{n}{2} = (2k-1)\,2^{k-1}$$

驗證：$k = 3$ 時 $5 \cdot 4 = 20$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 26, 'essay', 'Let $u$ and $v$ be two $n$ bit numbers, where we assume that $n$ is a power of 2 for simplicity. Clearly, multiplying $u$ and $v$ straightforwardly requires $O(n^2)$ steps.

(a) Please design a divide-and-conquer approach to compute the product of $u$ and $v$ in $O(n^{\log_2 3})$ time.

(b) Explain why the time complexity of your divide-and-conquer approach is $O(n^{\log_2 3})$.', '**(a)** Karatsuba 演算法。把兩數各切成高低兩半（各 $n/2$ bit）：

$$u = a \cdot 2^{n/2} + b, \qquad v = c \cdot 2^{n/2} + d$$

$$uv = ac \cdot 2^n + (ad + bc) \cdot 2^{n/2} + bd$$

直接算需要 4 次乘法。改成只算 3 次：

$$P_1 = ac, \quad P_2 = bd, \quad P_3 = (a + b)(c + d)$$

則 $ad + bc = P_3 - P_1 - P_2$，

$$uv = P_1 \cdot 2^n + (P_3 - P_1 - P_2)\cdot 2^{n/2} + P_2$$

三個乘法遞迴計算；乘以 $2^n$、$2^{n/2}$ 只是位移，加減法都是 $O(n)$。

**(b)** 3 個大小 $n/2$ 的子問題，加上 $O(n)$ 的加減與位移：

$$T(n) = 3T(n/2) + O(n)$$

$n^{\log_2 3} \approx n^{1.585}$ 比 $n$ 多項式地大，Master theorem case 1，$T(n) = O(n^{\log_2 3})$。（$a+b$、$c+d$ 可能多 1 bit，不影響漸近結果。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (5, 27, 'essay', 'A contiguous subsequence of a list $S$ is a subsequence made up of consecutive elements of $S$. For instance, if $S$ is 5, 15, –30, 10, –5, 40, 10, then 15, –30, 10 is a contiguous subsequence but 5, 15, 40 is not. Design a polynomial-time algorithm for the following task:

Input: A list $S$ of numbers $a_1, a_2, \ldots, a_n$.

Output: The contiguous subsequence of $S$ of maximum sum.

Note that a subsequence of length zero has sum zero.

For the preceding example, the answer would be 10, –5, 40, 10, with a sum of 55.', 'Kadane 演算法，$O(n)$。

令 $M(j)$ 為以 $a_j$ 結尾（可以是空的）的最大和：

$$M(0) = 0, \qquad M(j) = \max(0,\ M(j-1) + a_j)$$

答案是 $\max_j M(j)$。為了輸出序列本身，記錄每段的起點：

```text
best ← 0, bestL ← 1, bestR ← 0      // 空序列
cur ← 0, start ← 1
for j ← 1 to n
    if cur + a[j] > 0
        cur ← cur + a[j]
    else
        cur ← 0, start ← j + 1      // 從下一個重新開始
    if cur > best
        best ← cur, bestL ← start, bestR ← j
return a[bestL..bestR]
```

時間 $O(n)$、空間 $O(1)$。

例：5, 15, –30, 10, –5, 40, 10 的 $M$ 依序為 5, 20, 0, 10, 5, 45, 55，最大值 55，對應 10, –5, 40, 10。', NULL);

INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 1, 'essay', 'Define the following terms and describe the relationship between them:

Dynamic programming and optimal substructure property', '- **Dynamic programming**：把問題拆成重疊的子問題，每個子問題只算一次並把結果存起來（bottom-up 填表，或 top-down 加 memoization），再由子問題的解組合出原問題的解。
- **Optimal substructure**：問題的最佳解裡面，包含了子問題的最佳解。

**關係**：optimal substructure 是 DP 能夠正確運作的前提。只有最佳解可以由子問題的最佳解組成，DP 的遞迴式（例如 $c[i] = \min_k\{c[k] + \cdots\}$）才會給出正確答案。另一個前提是子問題重疊（overlapping subproblems），這決定 DP 是否比單純遞迴有效率。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 2, 'essay', 'What does dynamic programming have in common with divide-and-conquer? What is a principal difference between the two techniques?', '**共同點**：都把原問題拆成較小的子問題，先解子問題，再組合成原問題的解。

**主要差異**：

- Divide-and-conquer 的子問題**互相獨立**（例如 merge sort 的左右兩半），直接遞迴即可。
- Dynamic programming 的子問題**會重疊**，同一個子問題會被許多地方用到。DP 把每個子問題的答案存在表裡只算一次，避免重複計算（例如 Fibonacci 直接遞迴是指數時間，DP 只要 $O(n)$）。

此外 DP 多半用來解最佳化問題，需要 optimal substructure。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 3, 'truefalse', 'In a dynamic programming solution, its space complexity is always at least as large as the number of unique subproblems.', '錯。填表時常常只需要保留「還會被用到」的子問題結果，舊的可以丟掉。

例如 Fibonacci 有 $n$ 個子問題，但只要記住前兩項，空間 $O(1)$；LCS 只求長度時，表有 $mn$ 格，但只保留兩列即可，空間 $O(\min(m,n))$。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 4, 'choice', 'Which of the following algorithm employs dynamic programming?

(a) Prim''s algorithm for finding a minimum spanning tree
(b) Dijkstra algorithm for solving the single source shortest paths problem
(c) Floyd-Warshall for solving the all pair shortest paths problem
(d) Huffman algorithm for constructing a Huffman code
(e) Kruskal''s algorithm for finding a minimum spanning tree', '答案是 (c)。

Floyd-Warshall 用 $d^{(k)}[i,j] = \min\left(d^{(k-1)}[i,j],\ d^{(k-1)}[i,k] + d^{(k-1)}[k,j]\right)$ 逐步填表，是典型的 DP。Prim、Dijkstra、Huffman、Kruskal 都是 greedy 演算法。', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 5, 'essay', 'Design a dynamic programming algorithm for the change-making problem: given an amount $n$ and unlimited quantities of coins of each of the denominations (面額) $d_1, d_2, \ldots, d_m$, where $d_1 < d_2 < \cdots < d_m$, find the smallest number of coins that add up to $n$ or indicate that the problem does not have a solution', '令 $F(j)$ 為湊出金額 $j$ 所需的最少硬幣數（湊不出來時為 $\infty$）：

$$F(0) = 0, \qquad F(j) = 1 + \min_{i:\ d_i \le j} F(j - d_i)$$

（沒有任何 $d_i \le j$ 時 $F(j) = \infty$。）意思是：最後一枚硬幣是某個 $d_i$，剩下的 $j - d_i$ 也要用最少枚數湊出來。

```text
CHANGE-MAKING(n, d[1..m])
    F[0] ← 0
    for j ← 1 to n
        F[j] ← ∞
        for i ← 1 to m
            if d[i] ≤ j and F[j − d[i]] + 1 < F[j]
                F[j] ← F[j − d[i]] + 1
    if F[n] = ∞ return "no solution"
    return F[n]
```

時間 $O(nm)$、空間 $O(n)$。若要輸出用了哪些硬幣，另外記錄每個 $F[j]$ 選的是哪一種面額，再從 $n$ 往回追。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 6, 'essay', 'For **COIN-CHANGE** problem defined below, please calculate

(a) How many different sub-problems overall

(b) How many choices we have in determining which sub-problem(s) to use in an optimal solution.

[**COIN-CHANGE** problem: An amount of money $M$, and an array of $d$ denominations $c = (c_1, c_2, \ldots, c_d)$, in a decreasing order of value ($c_1 > c_2 > \ldots > c_d$). Please find a list of $d$ integers $i_1, i_2, \ldots, i_d$ such that $c_1 * i_1 + c_2 * i_2 + \cdots + c_d * i_d = M$ and $i_1 + i_2 + \ldots + i_d$ is minimal.]', '用 $F(m) = 1 + \min_{k:\ c_k \le m} F(m - c_k)$ 的寫法：

**(a)** 子問題是「湊出金額 $m$」，$m = 0, 1, \ldots, M$，共 $M + 1$ 個（不算 $0$ 則是 $M$ 個）。

**(b)** 每個子問題要決定最後一枚硬幣是哪一種面額，最多 $d$ 種選擇，每種選擇對應一個子問題 $F(m - c_k)$。

所以總時間是 $O(Md)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 7, 'essay', 'The rod-cutting problem is described as follows. Given a rod of length $n$ inches and a table of prices $p_i$ for $i = 1, 2, \ldots, n$, determine the maximum revenue $r_n$ obtainable by cutting up the rod and selling the pieces. An algorithm for solving the rod-cutting problem is shown below.

```text
BOTTOM-UP-CUT-ROD(p, n)
1. Let r[0..n] be a new array
2. r[0] = 0
3. for j = 1 to n
4.     q = -∞
5.     for i = 1 to j
6.         if q < p[i] + r[j - i]
7.             q = p[i] + r[j - i]
8.     r[j] = q
9. return r[n]
```

(a) What does line 8 store?

(b) Given a rod of 5 inches and the price table below, what if the output of BOTTOM-UP-CUT-ROD?

| length | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| price | 2 | 5 | 6 | 9 | 10 |

(c) Please modify the algorithm to return the decomposition (the best way to cut the rod) as well.', '**(a)** $r[j]$ 存長度 $j$ 的棒子能賣到的最大收益。

**(b)** 輸出 **12**。

| $j$ | 計算 $\max_i (p_i + r_{j-i})$ | $r_j$ |
|---|---|---|
| 1 | $2$ | 2 |
| 2 | $\max(2+2,\ 5)$ | 5 |
| 3 | $\max(2+5,\ 5+2,\ 6)$ | 7 |
| 4 | $\max(2+7,\ 5+5,\ 6+2,\ 9)$ | 10 |
| 5 | $\max(2+10,\ 5+7,\ 6+5,\ 9+2,\ 10)$ | 12 |

例如切成 2 + 2 + 1（$5 + 5 + 2$）或 2 + 3（$5 + 7$，其中 3 再切成 2 + 1）。

**(c)** 另開陣列 $s[j]$ 記錄長度 $j$ 時第一刀切下的長度：

```text
EXTENDED-BOTTOM-UP-CUT-ROD(p, n)
    r[0] = 0
    for j = 1 to n
        q = -∞
        for i = 1 to j
            if q < p[i] + r[j - i]
                q = p[i] + r[j - i]
                s[j] = i              // 記下最好的第一刀
        r[j] = q
    return r, s

PRINT-CUT-ROD-SOLUTION(p, n)
    (r, s) = EXTENDED-BOTTOM-UP-CUT-ROD(p, n)
    while n > 0
        print s[n]
        n = n - s[n]
```', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 8, 'choice', 'A hiker faces the knapsack problem. There are 7 items to be packed into the knapsack, each with value $v_i$ and weight $w_i$ as shown in the following table.

| $i$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| $v_i$ | 8 | 6 | 15 | 3 | 2 | 5 | 9 |
| $w_i$ | 2 | 3 | 5 | 4 | 3 | 2 | 6 |

The knapsack, which is initially empty, can hold a maximum weight of 16, so some item(s) must be left behind. The optimality criterion is to maximize the total value of the items that are placed in the knapsack. The hiker fills the knapsack one item at a time. Now consider the following two cases: (1) fractions of items cannot be packed, and (2) fractions of items can be packed. What are the optimal values of the items that are packed in these two cases respectively?

Give the answer in the form of (no-fractions-allowed, fractions-allowed).

(a) (28, 30.5)
(b) (37, 40)
(c) (30, 34)
(d) (38, 40)
(e) (34, 38.5)', '答案是 (d) (38, 40)。

**可以切（fractional）**：依單位價值 $v_i/w_i$ 由大到小裝：

| 物品 | 1 | 3 | 6 | 2 | 7 | 4 | 5 |
|---|---|---|---|---|---|---|---|
| $v_i/w_i$ | 4 | 3 | 2.5 | 2 | 1.5 | 0.75 | 0.67 |

裝 1、3、6、2（重 12，價值 34），剩 4 的空間裝 $4/6$ 個物品 7（價值 6），總價值 **40**。

**不能切（0/1）**：要湊出重量不超過 16 的最大價值。

- 1、3、2、7：重 $2+5+3+6 = 16$，價值 $8+15+6+9 = 38$。
- 1、3、6、7：重 15，價值 37；1、3、6、2、4：重 16，價值 37。

包含 1、3、6 時剩 7 的空間最多再拿價值 9，總共 37；不拿 6 時 1、3、2、7 剛好裝滿得到 38。用 DP（$n \times W$ 的表）可以確認最大值是 **38**。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 9, 'truefalse', 'True or false, please explain your answer.

0-1 knapsack problem can be solved by greedy strategy.', '錯。0-1 knapsack 沒有 greedy-choice property，要用 DP。

反例：容量 50，物品 (重 10, 價值 60)、(重 20, 價值 100)、(重 30, 價值 120)。依單位價值 greedy 會先拿 6 元/kg 和 5 元/kg 的兩個，價值 160，剩下 20 的空間放不下第三個；最佳解是後兩個，價值 220。

（fractional knapsack 才能用 greedy。）', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 10, 'essay', 'Given a store of $n$ items, what''s the least upper bound (in Big-O notation) of the running time of the solutions to the following problems:

(a) Fractional knapsack problem;

(b) General 0/1 knapsack problem.', '**(a)** $O(n \log n)$：依單位價值排序後 greedy 地裝。（用線性時間的 weighted median 技巧可以做到 $O(n)$。）

**(b)** $O(nW)$，$W$ 是背包容量，用 DP 填 $n \times W$ 的表。這是 pseudo-polynomial：$W$ 只需要 $\lg W$ 個 bit 表示，對輸入長度而言是指數時間。0/1 knapsack 是 NP-complete，目前沒有已知的多項式時間演算法；以物品個數表示則是 $O(2^n)$。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (2, 6, 11, 'The knapsack problem can be defined as follows. You may assume that it takes $O(1)$ time to perform an arithmetic operation on a pair of integers in $[U^2]$ for some $U \ge 2^{32}$ where $[X] := \{0, 1, 2, \ldots, X - 1\}$.

Input: an integer $m$ and $n$ pairs of positive integers $(w_1, v_1), (w_2, v_2), \ldots, (w_n, v_n)$, where $m, n \in [U]$ and $w_i, v_i \in [U]$ for every $i \in \{1, 2, \ldots, n\}$

Goal: output a subset $S$ of $\{1, 2, \ldots, n\}$

$$\sum_{i \in S} w_i \le m \quad \text{and} \quad \sum_{i \in S} v_i \text{ is the largest possible}$$');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 11, 'choice', 'If $m = \Theta(n^2)$, then the above knapsack problem is known to be solvable in \_\_\_\_ time (as best as possible).

(a) $O(n)$
(b) $O(n \log n)$
(c) $O(n^2)$
(d) $O(nm)$
(e) none of the above', '答案是 (d) $O(nm)$。

一般的 0/1 knapsack 用 DP 填 $n \times m$ 的表，$O(nm) = O(n^3)$。沒有其他限制時，目前沒有更好的已知方法。', 'D', 2, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 11, 'choice', 'If $m = \Theta(n^2)$ and $w_i \in \{1\}$ for every $i \in \{1, 2, \ldots, n\}$, then the above knapsack problem is known to be solvable in \_\_\_\_ time (as best as possible).

(a) $O(n)$
(b) $O(n \log n)$
(c) $O(n^2)$
(d) $O(nm)$
(e) none of the above', '答案是 (a) $O(n)$。

所有重量都是 1，總重量只有 $n$。$m = \Theta(n^2)$，$n$ 夠大時 $m \ge n$，全部物品都裝得下，直接全拿即可，讀完輸入就結束。（就算 $m < n$，也只要用線性時間的 selection 找出價值前 $m$ 大的物品，仍是 $O(n)$。）', 'A', 2, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 11, 'choice', 'If $m = \Theta(n^2)$ and $w_i \in \{1, 2\}$ for every $i \in \{1, 2, \ldots, n\}$, then the above knapsack problem is known to be solvable in \_\_\_\_ time (as best as possible).

(a) $O(n)$
(b) $O(n \log n)$
(c) $O(n^2)$
(d) $O(nm)$
(e) none of the above', '答案是 (a) $O(n)$。

總重量最多 $2n$，而 $m = \Theta(n^2)$，$n$ 夠大時 $m \ge 2n$，全部物品都裝得下，直接全拿，$O(n)$。

（容量不夠時的一般做法：重量 1、2 的物品各自依價值排序，枚舉拿幾個重量 2 的物品，其餘容量拿重量 1 的前幾名，用 prefix sum 算總價值，$O(n \log n)$。）', 'A', 2, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 12, 'choice', 'Below is Subset Sum Dynamic Programming (SSDP) algorithm to solve the subset sum problem, as described below. Given a set $S$ of $n$ positive integers, and a specific integer $c$, determine if there exists a subset $S''$ of $S$ such that the sum of elements in $S''$ is $c$. Choose the correct statement(s).

**Algorithm** SSDP

**Input:** a set $S = \{v_1, \ldots, v_n\}$ of $n$ positive integers, and a positive integer $c$

**Output:** "yes" if there exists a subset $S''$ of $S$ such that the sum of elements in $S''$ is $c$; otherwise, "no"

```text
1   for w ← 0 to c do
2       v[0, w] = 0
3   for i ← 1 to n do
4       for w ← 0 to c do
5           if v_i ≤ w then
6               v[i, w] ← max(v[i - 1, w], v_i + v[i - 1, w - v_i])
7           else
8               v[i, w] ← v[i - 1, w]
9   if v[n, c] = c then
10      return "yes"
11  else
12      return "no"
```

(a) The time complexity of the SSDP algorithm is $O(n \cdot c)$.
(b) The time complexity of the SSDP algorithm is $O(n \cdot c^2)$.
(c) The SSDP algorithm is a pseudo-polynomial time-complexity algorithm.
(d) The subset sum problem is a P problem.
(e) The subset sum problem is an NP-complete problem.', '答案是 (a)(c)(e)。

- (a) 對：雙層迴圈填 $(n+1)\times(c+1)$ 的表，每格 $O(1)$。
- (b) 不選：題目問的是這個演算法的時間複雜度，緊的界是 $O(nc)$。
- (c) 對：$c$ 只要 $\lg c$ 個 bit 就能表示，$O(nc)$ 對輸入長度是指數時間，屬於 pseudo-polynomial。
- (d) 錯：subset sum 是 NP-complete，除非 P = NP，否則不在 P 裡。
- (e) 對。

（這個表其實是把 subset sum 當成「重量 = 價值 = $v_i$、容量 $c$」的 0/1 knapsack，最大價值剛好等於 $c$ 就代表湊得出來。）', 'ACE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 13, 'essay', '(a) Let $S$ be a set of $n$ positive integers, and we are interested if we can select some of the integers from $S$ so that their sum is exactly $m$. Explain in details how this can be done in $O(nm)$ time.

(b) The above problem is called a subset sum problem, which is NP-hard. So far, no polynomial-time algorithms are known to solve an NP-hard problem. Explain why an $O(nm)$-time algorithm is not considered as a polynomial-time algorithm for the subset sum problem.', '**(a)** 令 $S = \{s_1, \ldots, s_n\}$，$P[i][j]$ 表示「前 $i$ 個數能不能湊出 $j$」：

$$P[0][0] = \text{true}, \quad P[0][j] = \text{false}\ (j > 0)$$

$$P[i][j] = P[i-1][j] \ \lor\ \left(j \ge s_i \land P[i-1][j - s_i]\right)$$

第 $i$ 個數要嘛不選（看 $P[i-1][j]$），要嘛選（看 $P[i-1][j-s_i]$）。依 $i = 1..n$、$j = 0..m$ 填表，答案是 $P[n][m]$。表有 $(n+1)(m+1)$ 格，每格 $O(1)$，總共 $O(nm)$。要找出選了哪些數，從 $P[n][m]$ 往回追即可。

**(b)** 多項式時間是相對於**輸入長度**而言。$m$ 只要用 $\lg m$ 個 bit 寫出來，所以輸入長度大約是 $O(n \lg U)$。$O(nm) = O(n \cdot 2^{\lg m})$，對輸入長度是**指數**時間；把 $m$ 的位數加倍，執行時間會變成平方。這種「對數值大小是多項式、對位數是指數」的演算法稱為 pseudo-polynomial。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (3, 6, 14, 'Answer the following questions, where multiple selections are allowed.');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 14, 'choice', 'Which one is the running time complexity for the fractional knapsack problem, where a store has $n$ items?

(A) $O(n\log n)$
(B) $O(n^2)$
(C) $O(n^2\log n)$
(D) $O(n^3)$', '答案是 (A) $O(n \log n)$。

依單位價值排序 $O(n \log n)$，再從單位價值最高的開始裝，$O(n)$。其餘選項雖然也是上界，但不是這個問題的時間複雜度。', 'A', 3, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 14, 'choice', 'Which one is the running time complexity for the general 0-1 knapsack problem?

(A) polynomial
(B) exponential
(C) NP-complete
(D) none of above', '答案是 (B)(C)。

0-1 knapsack（判定版本）是 NP-complete，目前已知的演算法都是指數時間：DP 的 $O(nW)$ 只是 pseudo-polynomial，對輸入長度仍是指數。除非 P = NP，否則沒有多項式時間演算法。', 'BC', 3, 2);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (4, 6, 15, 'Calculate the minimum number of multiplications necessary to find the matrix product ABCDE. The dimensions of each of the matrices are listed below:

| Matrix | Dimensions |
|---|---|
| $A_1$ | $2 \times 4$ |
| $A_2$ | $4 \times 3$ |
| $A_3$ | $3 \times 2$ |
| $A_4$ | $2 \times 5$ |
| $A_5$ | $5 \times 1$ |');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 15, 'choice', 'What kind of algorithm you should apply to obtain an optimal solution?

(a) divide and conquer
(b) dynamic programming
(c) greedy
(d) heuristic
(e) approximation', '答案是 (b) dynamic programming。

Matrix-chain multiplication 有 optimal substructure（最佳括號法的左右兩段也是最佳的），而且子問題 $A_i \cdots A_j$ 會重疊，用 DP 在 $O(n^3)$ 時間解。', 'B', 4, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 15, 'choice', 'What is the minimum number of multiplications to compute matrix product ABCDE?

(a) 24
(b) 56
(c) 64
(d) 36
(e) 28', '答案是 (d) 36。

維度序列 $p = \langle 2, 4, 3, 2, 5, 1 \rangle$，$m[i,j] = \min_{i \le k < j}\left(m[i,k] + m[k+1,j] + p_{i-1}p_kp_j\right)$：

| 長度 | 結果 |
|---|---|
| 2 | $m_{12} = 24$，$m_{23} = 24$，$m_{34} = 30$，$m_{45} = 10$ |
| 3 | $m_{13} = 36$，$m_{24} = 64$，$m_{35} = 16$ |
| 4 | $m_{14} = 56$，$m_{25} = 28$ |
| 5 | $m_{15} = 36$ |

$m_{15}$ 的各種切法：$k=1$：$m_{25} + 2\cdot4\cdot1 = 28 + 8 = 36$；$k=2$：$24 + 16 + 6 = 46$；$k=3$：$36 + 10 + 4 = 50$；$k=4$：$56 + 10 = 66$。最小值 36。', 'D', 4, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 15, 'choice', 'What is the optimal parenthesization of $A_1 A_2 A_3 A_4 A_5$?

(a) $(A_1 A_2) A_3 (A_4 A_5)$
(b) $(A_1 (A_2 A_3) (A_4 A_5)$
(c) $A_1 (A_2 ((A_3 A_4) A_5))$
(d) $A_1 (A_2 A_3) (A_4 A_5)$
(e) None of above', '答案是 (e)。

由上一小題的 $s$ 表回推：$m_{15}$ 在 $k=1$ 切，$m_{25}$ 在 $k=2$ 切（$4\cdot3\cdot1 + 16 = 28$），$m_{35}$ 在 $k=3$ 切（$3\cdot2\cdot1 + 10 = 16$），所以最佳括號法是

$$A_1(A_2(A_3(A_4A_5)))$$

成本 $10 + 6 + 12 + 8 = 36$。選項 (c) 先算 $A_3A_4$，成本是 $30 + 15 + 12 + 8 = 65$，不是最佳。', 'E', 4, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 16, 'choice', 'Amount of time required by the dynamic programming algorithm for finding the optimal parenthesization of a sequence of $n$ matrices

(A) $O(n\log n)$
(B) $O(\log n)$
(C) $O(n^2)$
(D) $O(n^3)$
(E) $O(n)$', '答案是 (D) $O(n^3)$。

表 $m[i,j]$ 有 $O(n^2)$ 格，每格要試 $O(n)$ 個切點 $k$，總共 $O(n^3)$；空間 $O(n^2)$。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 17, 'essay', 'Given a chain $\langle A_1, \ldots, A_n \rangle$ of $n$ matrices, where matrix $A_i$, $i = 1, \ldots, n$, has dimension $p_{i-1} \times p_i$, the matrix-chain multiplication problems is to fully parenthesize the product $A_1 \ldots A_n$ in a way that minimizes the number of scalar multiplications. We can use the dynamic programming strategy to solve the matrix-chain multiplication problem as follows. Define $m[i, j]$ to be the minimum number of scalar multiplications needed to compute the matrix product $A_i \ldots A_j$, $i \le j$. Since we know the value of $m[i, j]$ for $i = j$, we can then calculate $m[1, n]$ in a bottom-up manner as the minimum number of scalar multiplications for the product $A_1 \ldots A_n$ be a recursive form of $m[i, j]$.

**Write down the recursive form of $m[i, j]$.**', '$$
m[i,j] =
\begin{cases}
0 & \text{if } i = j \\
\displaystyle\min_{i \le k < j} \left\{ m[i,k] + m[k+1,j] + p_{i-1}\,p_k\,p_j \right\} & \text{if } i < j
\end{cases}
$$

在 $A_k$ 和 $A_{k+1}$ 之間切開：左邊 $A_i \cdots A_k$ 的結果是 $p_{i-1} \times p_k$，右邊是 $p_k \times p_j$，最後相乘再花 $p_{i-1}p_kp_j$ 次乘法。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 18, 'choice', 'Determine the expected search cost of an optimal binary search tree for a set of $n = 5$ keys with the following probabilities. We assume that all searches are successful.

| key | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| probability | .25 | .2 | .05 | .2 | .3 |

(a) 2.15
(b) 1.15
(c) 2.10
(d) 1.10
(e) 2.0', '答案是 (c) 2.10。

期望成本 $= \sum p_i \cdot (\text{depth}_i + 1)$。DP：$e[i,j] = \min_{i \le r \le j}\left(e[i,r-1] + e[r+1,j]\right) + w(i,j)$，$w(i,j) = p_i + \cdots + p_j$，空樹 $e = 0$。

| 範圍 | $e$ | 根 |
|---|---|---|
| 1..2 | 0.65 | 1 |
| 2..3 | 0.30 | 2 |
| 3..4 | 0.30 | 4 |
| 4..5 | 0.70 | 5 |
| 1..3 | 0.80 | 1 或 2 |
| 2..4 | 0.75 | 2 或 4 |
| 3..5 | 0.85 | 5 |
| 1..4 | 1.25 | 2 |
| 2..5 | 1.35 | 4 |
| 1..5 | **2.10** | 2 或 4 |

例如以 key 2 為根：左子樹 {1}，右子樹 {3,4,5} 以 5 為根、4 在其左、3 在 4 的左邊。

$$0.2 \cdot 1 + 0.25 \cdot 2 + 0.3 \cdot 2 + 0.2 \cdot 3 + 0.05 \cdot 4 = 2.10$$', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 19, 'essay', 'A subsequence of a sequence $S$ is obtained by deleting zero or more elements from $S$. Given two sequences, the longest common subsequence (LCS) problem is to find a subsequence that is common to both sequences and its length is maximized. Complete the following pseudocode for computing the length of an LCS and for delivering an LCS by filling **3A**, **3B**, and **3C**.

```text
Algorithm LCS_LENGTH(A = <a_1, a_2, ..., a_m>, B = <b_1, b_2, ..., b_n>)
begin
    for i ← 0 to m do len[i, 0] ← 0
    for j ← 1 to n do len[0, j] ← 0
    for i ← 1 to m do
        for j ← 1 to n do
            if a_i = b_j then
                len[i, j] ← [3A]
                prev[i, j] ← "↖"
            else if len[i - 1, j] ≥ len[i, j - 1] then
                len[i, j] ← len[i - 1, j]
                prev[i, j] ← "↑"
            else
                len[i, j] ← len[i, j - 1]
                prev[i, j] ← "←"
    return len and prev
end
```

```text
Algorithm LCS_OUTPUT(A = <a_1, a_2, ..., a_m>, prev, i, j)
begin
    if i = 0 or j = 0 then return
    if prev[i, j] = "↖" then
        LCS_OUTPUT([3B])
        print [3C]
    else if prev[i, j] = "↑" then LCS_OUTPUT(A, prev, i - 1, j)
    else LCS_OUTPUT(A, prev, i, j - 1)
end
```', '- **3A**：`len[i - 1, j - 1] + 1`
- **3B**：`A, prev, i - 1, j - 1`
- **3C**：`a_i`

$a_i = b_j$ 時這個字元一定可以放進 LCS，長度是 $a_1..a_{i-1}$ 和 $b_1..b_{j-1}$ 的 LCS 再加 1。輸出時先遞迴印出前面的部分，再印 $a_i$，順序才會是由前往後。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 20, 'essay', 'At 9am, 14 ships are leaving for the other side as shown below, where the English alphabets mean the types of those ships. For safety reasons, each ship can only stop at a pier having the same alphabet, and, if the routes of two ships cross each other, one ship needs to wait 15 minutes before leaving.

| pier | D | F | A | D | B | D | C | E | B | E | A | G | C | F |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

（river）

| ship | E | F | B | E | G | E | C | A | E | B | D | A | B | D |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| index number | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 |

(a) Write down the maximum number of ships which can leave at 9am.

(b) Following (a), write down the index numbers (between 1 and 14) of the ships which can leave at 9am.', '9 點能同時出發的船，航線不能交叉：如果船 $i < j$ 分別停到碼頭 $p < q$，順序必須一致。所以這就是 pier 序列和 ship 序列的 **LCS**。

- pier：D F A D B D C E B E A G C F
- ship：E F B E G E C A E B D A B D

**(a)** LCS 長度為 **6**。

**(b)** 一組解是 F B C E B A：

| 船的編號 | 2 | 3 | 7 | 9 | 10 | 12 |
|---|---|---|---|---|---|---|
| 類型 | F | B | C | E | B | A |
| 停靠的碼頭（由左數） | 2 | 5 | 7 | 8 | 9 | 11 |

LCS 不一定唯一，其他長度 6 的共同子序列也是正確答案。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 21, 'essay', '(a) Describe an algorithm to find a longest common subsequence (LCS) of two given strings $x$ and $y$.

(b) Use your algorithm to find a LCS of $\langle 1,0,1,1,0,1,0,1 \rangle$ and $\langle 0,1,1,1,1,0,0,1,0 \rangle$ step by step.', '**(a)** 令 $c[i,j]$ 為 $x_1..x_i$ 與 $y_1..y_j$ 的 LCS 長度：

$$
c[i,j] =
\begin{cases}
0 & i = 0 \text{ or } j = 0 \\
c[i-1,j-1] + 1 & x_i = y_j \\
\max(c[i-1,j],\ c[i,j-1]) & x_i \ne y_j
\end{cases}
$$

逐列填表，同時記錄每格是從哪個方向來的（↖、↑、←），最後從 $c[m,n]$ 沿箭頭往回走，遇到 ↖ 就把該字元放進 LCS。時間與空間 $O(mn)$。

**(b)** $x = 10110101$（列）、$y = 011110010$（行），$c$ 表如下：

| | | 0 | 1 | 1 | 1 | 1 | 0 | 0 | 1 | 0 |
|---|---|---|---|---|---|---|---|---|---|---|
| | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1 | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| 0 | 0 | 1 | 1 | 1 | 1 | 1 | 2 | 2 | 2 | 2 |
| 1 | 0 | 1 | 2 | 2 | 2 | 2 | 2 | 2 | 3 | 3 |
| 1 | 0 | 1 | 2 | 3 | 3 | 3 | 3 | 3 | 3 | 3 |
| 0 | 0 | 1 | 2 | 3 | 3 | 3 | 4 | 4 | 4 | 4 |
| 1 | 0 | 1 | 2 | 3 | 4 | 4 | 4 | 4 | 5 | 5 |
| 0 | 0 | 1 | 2 | 3 | 4 | 4 | 5 | 5 | 5 | 6 |
| 1 | 0 | 1 | 2 | 3 | 4 | 5 | 5 | 5 | 6 | 6 |

LCS 長度 **6**，往回追得到其中一個 LCS：$\langle 1, 1, 1, 0, 1, 0 \rangle$。

（題目原文寫 longest common substring，但 (b) 要求的是 LCS，也就是 subsequence。若真的要求連續的 substring，遞迴式改成 $x_i = y_j$ 時 $c[i,j] = c[i-1,j-1]+1$，否則 $c[i,j] = 0$，答案取整張表的最大值。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 22, 'essay', 'A palindrome is a string that reads the same from the left and from the right. For example, REDDER, I, ROTATOR, MOM, are palindromes. From a non-palindrome string, you can always remove an arbitrary number of characters from it to make it a palindrome. For example, from both ADAM and ADMA, you can remove ''M'' to obtain a palindrome, ADA. In both cases, we say that ADA is the longest palindrome subsequence in the original strings, ADAM and ADMA. We would like to derive a dynamic programming algorithm to determine the length of the longest palindrome subsequence in a string. You are given the string $S$ of length $n$ in the form of a character array $S = s[\,]$, where $s[i]$ is the $i$-th character in the string, $1 \le i \le n$.

(a) As the first step, please complete the following equation to represent the length of the longest palindrome subsequence in the given string S by filling out the blanks. $L(i, j)$ represents the length of the longest palindrome subsequence in $s[i..j]$, a substring of $S$ that starts from the $i$-th character and ends at the $j$-th character of $S$, $L(i, j)$ is defined for $1 \le i \le n$, $1 \le j \le n$, $j \ge i - 1$, and

$$
L(i, j) =
\begin{cases}
\underline{\quad(1)\quad}, & \text{if } i = j + 1 \\
\underline{\quad(2)\quad}, & \text{if } i = j \\
\underline{\quad(3)\quad}, & \text{if } i < j \text{ and } s[i] == s[j] \\
\underline{\quad(4)\quad}, & \text{otherwise.}
\end{cases}
$$

(b) Calculate the length of the longest palindrome sequence in the string CABDAACBADFA.', '**(a)**

1. $0$（空字串）
2. $1$（單一字元本身就是回文）
3. $L(i+1, j-1) + 2$（頭尾相同，兩個都放進回文）
4. $\max\left(L(i+1, j),\ L(i, j-1)\right)$（頭尾不同，至少丟掉其中一個）

依子字串長度由短到長填表，時間 $O(n^2)$。

**(b)** 長度為 **7**。

字串的位置：1 C、2 A、3 B、4 D、5 A、6 A、7 C、8 B、9 A、10 D、11 F、12 A。

一組最長回文子序列是 **ADACADA**，取第 2、4、5、7、9、10、12 個字元。（ADAAADA、ADABADA 也是長度 7 的解。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 23, 'essay', 'In the longest-common-subsequence (LCS) problem, we are given two sequences $X = \langle x_1, x_2, \ldots, x_m \rangle$ and $Y = \langle y_1, y_2, \ldots, y_n \rangle$ and want to find a maximum-length common subsequence (not necessarily a continuous sequence of characters) of $X$ and $Y$.

(c) **Edit distance.** Now we are interested in the similarity of $X$ and $Y$. Given the following operations, the edit distance from $X$ and $Y$ is the minimal number of operations that transform $X$ to $Y$.

- **Replace**: set $x_i$ to some other character
- **Insert**: add a character into the sequence
- **Delete**: remove a character into the sequence

For example, given the sequence $X$ = GATCG and $Y$ = CAATG, the edit distance is 3 because we will need 3 operations: replace the first G by C, insert A and delete C.

$$\text{GATCG} \;\to\; \text{C}\,\text{A}\,\underline{\text{A}}\,\text{T}\,\cancel{\text{C}}\,\text{G} \;=\; \text{CAATG}$$

Please write down the recursive formula that finds the edit distance of two sequences.

(d) Please compute the edit distance for the sequences $X$ = GAC and $Y$ = AGCAT.', '**(c)** 令 $D[i,j]$ 為把 $x_1..x_i$ 轉成 $y_1..y_j$ 的最少操作數：

$$D[i,0] = i, \qquad D[0,j] = j$$

$$
D[i,j] = \min
\begin{cases}
D[i-1,j] + 1 & \text{delete } x_i \\
D[i,j-1] + 1 & \text{insert } y_j \\
D[i-1,j-1] + [x_i \ne y_j] & \text{replace（相同時不必操作）}
\end{cases}
$$

**(d)** 編輯距離為 **3**。

| | | A | G | C | A | T |
|---|---|---|---|---|---|---|
| | 0 | 1 | 2 | 3 | 4 | 5 |
| G | 1 | 1 | 1 | 2 | 3 | 4 |
| A | 2 | 1 | 2 | 2 | 2 | 3 |
| C | 3 | 2 | 2 | 2 | 3 | 3 |

從表的右下角往回推，一組 3 步的操作：

1. 在開頭**插入 A**：GAC → AGAC
2. 在 G 後面**插入 C**：AGAC → AGCAC
3. 把最後的 C **替換**成 T：AGCAC → AGCAT', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 24, 'essay', 'Below is the description of the Minimum Edit Cost (MEC) problem, described as follows. Assuming string $A = a_1a_2 \ldots a_m$ and string $B = b_1b_2 \ldots b_n$, the MEC problem is to find a sequence of edit operations such that the total cost of the operations in the sequence is minimized. There are three types of operations of costs 1, 2 and 3, as shown below.

Operation 1: Deletion of a character from $A$ (cost 1)

Operation 2: Insertion of a character into $A$ (cost 2)

Operation 3: Substitution of a character in $A$ with another character (cost 3)

The MEC problem can be solved by a dynamic programming algorithm, which stores in the array element $c[i, j]$ the minimum cost of operations to transform substring $a_1a_2 \ldots a_i$ of $A$ to substring $b_1b_2 \ldots b_j$ of $B$, where $0 \le i \le m$ and $0 \le j \le n$. The recursive relations and the boundary conditions of $c[i, j]$ are the core of the dynamic programming algorithms. Write down:

(a) The recursive relation of $c[i, j]$.

(b) The boundary conditions of $c[i, j]$.', '**(a)** 對 $1 \le i \le m$、$1 \le j \le n$：

$$
c[i,j] = \min
\begin{cases}
c[i-1,j] + 1 & \text{刪除 } a_i \\
c[i,j-1] + 2 & \text{插入 } b_j \\
c[i-1,j-1] + \begin{cases} 0 & a_i = b_j \\ 3 & a_i \ne b_j \end{cases} & \text{替換（相同時不必操作）}
\end{cases}
$$

**(b)**

$$c[0,0] = 0, \qquad c[i,0] = i \ (\text{刪掉 } i \text{ 個字元}), \qquad c[0,j] = 2j \ (\text{插入 } j \text{ 個字元})$$

（替換的成本 3 剛好等於刪除 + 插入，所以替換永遠不會比「刪一個再插一個」便宜。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 25, 'essay', 'The longest monotonically increasing subsequence (or longest ascending subsequence) problem is defined as follows: Given an integer sequence $a_1, a_2, \ldots, a_n$, find the largest $k$ such that there exist indices $i_1, i_2, \ldots, i_k$ satisfying $1 \le i_1 < i_2 < \cdots < i_k \le n$ and $a_{i_1} < a_{i_2} < \cdots < a_{i_k}$.

(1) Find a longest increasing subsequence of (1, 8, 4, 12, 2, 10, 6).

(2) Give an $O(n^2)$-time algorithm to find the longest monotonically increasing subsequence of a sequence of $n$ numbers.', '**(1)** 最長長度為 **3**，例如 $\langle 1, 4, 10 \rangle$（另外還有 1, 8, 12／1, 4, 12／1, 4, 6／1, 2, 10 等）。

**(2)** 令 $L[i]$ 為以 $a_i$ 結尾的最長遞增子序列長度：

$$L[i] = 1 + \max\{L[j] : j < i,\ a_j < a_i\} \quad (\text{沒有這樣的 } j \text{ 時 } L[i] = 1)$$

```text
LIS(a[1..n])
    for i ← 1 to n
        L[i] ← 1, prev[i] ← NIL
        for j ← 1 to i − 1
            if a[j] < a[i] and L[j] + 1 > L[i]
                L[i] ← L[j] + 1, prev[i] ← j
    k ← argmax L[k]
    沿著 prev 從 k 往回追,反轉後輸出
```

雙層迴圈 $O(n^2)$。以 (1) 為例，$L$ = 1, 2, 2, 3, 2, 3, 3。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 26, 'essay', 'The string matching problem can be formulated as the following. Given a text $T[1, \ldots, n]$ ($n$ characters) and a pattern $P[1, \ldots, m]$ ($m \le n$) (both of which are strings over the same alphabet), find all occurrences of $P$ in $T$. We say that $P$ occurs in $T$ with shift $s$ if $P[1, \ldots, m] = T[s + 1, \ldots, s + m]$.

(a) What is the lower bound of any string matching algorithm and why is it?

(b) Knuth-Morris-Pratt (KMP) algorithm is an efficient string matching algorithm which requires a preprocessing. What is its running time for preprocessing and matching respectively?

(c) During preprocessing, the KMP algorithm computes a prefix function $\pi: \{1, \ldots, m\} \to \{0, \ldots, m - 1\}$. What is the prefix function given the following text and pattern?

(d) Find all occurrence shifts.

| $T$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| | a | a | b | a | b | b | a | b | a | b | b | b | a | b | a | b | b | a | a | a | b | b |

| $P$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| | a | b | a | b | b | a | a | a |', '**(a)** $\Omega(n + m)$。不讀完 text 的每個字元，就無法確定沒讀到的位置是否出現 pattern（對手可以改那個字元讓答案改變）；pattern 也必須讀完。

**(b)** 前處理（計算 $\pi$）$\Theta(m)$，比對 $\Theta(n)$。

**(c)** $\pi[q]$ = $P[1..q]$ 中「既是真前綴又是後綴」的最長長度：

| $q$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| $P[q]$ | a | b | a | b | b | a | a | a |
| $\pi[q]$ | 0 | 0 | 1 | 2 | 0 | 1 | 1 | 1 |

**(d)** 只有 **shift 12**：$T[13..20]$ = a b a b b a a a $= P$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 27, 'essay', 'In the data structure queue, elements can be added to one end and removed from the other. Different from queues, a deque allows elements to be added to and removed from both ends.

Given a deque with a permutation of the numbers from 1 to $n$ ($n \ge 5$), we want to remove all of the numbers to form a sequence $\langle a_1, a_2, a_3, \ldots, a_n \rangle$ that maximizes the alternative sum ($a_1 - a_2 + a_3 \ldots \pm a_n$), where $a_1$ is the first number removed, $a_2$ is the second number, and so on. For example, suppose a deque contains 5 numbers as follows:

(head) 2, 3, 1, 4, 5 (rear)

One possible generated sequence is $\langle 5, 2, 4, 1, 3 \rangle$ whose alternative sum is 9.

(1) Give an example to demonstrate that the problem cannot be solved by a greedy algorithm, which first removes the larger one of the two ends, then removing in the order of the smaller one, the larger one, the smaller one, etc. Show your calculation.

(2) Devise an $O(n^2)$ algorithm to generate the optimal sequence for a given deque. Explain how your algorithm works on the example you give previously.', '**(1)** 反例：(head) 3, 1, 2, 4, 5 (rear)

greedy 的過程（奇數次拿兩端較大的、偶數次拿較小的）：

| 步驟 | 兩端 | 取出 | 剩下 |
|---|---|---|---|
| 1（大） | 3, 5 | 5 | 3, 1, 2, 4 |
| 2（小） | 3, 4 | 3 | 1, 2, 4 |
| 3（大） | 1, 4 | 4 | 1, 2 |
| 4（小） | 1, 2 | 1 | 2 |
| 5（大） | 2 | 2 | |

$5 - 3 + 4 - 1 + 2 = 7$。

但取出順序 $\langle 3, 1, 5, 2, 4 \rangle$（head、head、rear、head、rear）得到 $3 - 1 + 5 - 2 + 4 = 9$，比 greedy 好。

**(2)** 剩下的一定是原 deque 的一段連續區間 $d[i..j]$。已經取出 $n - (j - i + 1)$ 個，下一個取出的數符號固定：

$$s(i,j) = \begin{cases} +1 & n - (j-i+1) \text{ 為偶數} \\ -1 & \text{否則} \end{cases}$$

令 $F(i,j)$ 為從 $d[i..j]$ 開始、把剩下的數全部取出能得到的最大和：

$$F(i,i) = s(i,i)\cdot d[i], \qquad F(i,j) = \max\left(s(i,j)\,d[i] + F(i+1,j),\ \ s(i,j)\,d[j] + F(i,j-1)\right)$$

依區間長度由短到長填表，共 $O(n^2)$ 格、每格 $O(1)$，總時間 $O(n^2)$；記下每格選了 head 還是 rear，從 $F(1,n)$ 往回追就得到取出順序。

套用在例子 3, 1, 2, 4, 5：$F(1,5) = 9$，回推依序取 head(3)、head(1)、rear(5)、head(2)、rear(4)，就是 (1) 中的最佳解。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (5, 6, 28, 'Given a sequence of $n$ positive numbers, we want to put $n - 1$ pairs of parentheses around the $n$ numbers, such that the total sum of the $n - 1$ intermediate sums is minimized. For example, given fours positive numbers in order 4, 1, 2, 3, we can put three pairs of parentheses around and add them $((4 + 1) + (2 + 3)) = ((5) + (5)) = (10)$. Note that three intermediate sums are generated, namely 5, 5, and 10. The total sum of these three numbers is $5 + 5 + 10 = 20$. If we put the parentheses differently as $(4 + ((1 + 2) + 3))$, the three intermediate sums generated are 3, 6, and 10 and the sum is 19.

Consider the input: 4, 4, 8, 5, 4, 3, 5. Let the smallest intermediate sum be $X$.');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 28, 'choice', '$X$ mod 10 is \_\_\_\_.

(a) 1
(b) 2
(c) 3
(d) 4
(e) 5', '答案是 (a) 1，因為 $X = 91$。

這和 matrix-chain 同一型的 DP。令 $C[i,j]$ 為把第 $i$ 到 $j$ 個數加起來的最小成本，$W(i,j)$ 為這段的總和：

$$C[i,i] = 0, \qquad C[i,j] = \min_{i \le k < j}\left(C[i,k] + C[k+1,j]\right) + W(i,j)$$

最後一次加法的結果一定是整段總和，所以要加上 $W(i,j)$。對 4, 4, 8, 5, 4, 3, 5 計算得 $C[1,7] = 91$，一種最佳括號法：

$$\big((4 + 4) + 8\big) + \big((5 + 4) + (3 + 5)\big)$$

中間和為 $8, 16, 9, 8, 17, 33$，合計 $8 + 16 + 9 + 8 + 17 + 33 = 91$。', 'A', 5, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 28, 'choice', 'The integer part of $X$ / 10 is \_\_\_\_.

(a) 6
(b) 7
(c) 8
(d) 9
(e) 5', '答案是 (d) 9。$X = 91$，$\lfloor 91 / 10 \rfloor = 9$。', 'D', 5, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 28, 'choice', 'Which statement about this question is correct?

(a) It needs exponential time to find the answer.
(b) This problem does not have an optimal substructure property.
(c) The best solution is smaller than 50.
(d) The best solution is smaller than 100.
(e) It does NOT have an $O(n^2)$-time algorithm.', '答案是 (d)。

- (a) 錯：DP 只要 $O(n^3)$。
- (b) 錯：最佳解的左右兩段也必須是最佳的，DP 正是靠這個性質。
- (c) 錯、(d) 對：$X = 91$。
- (e) 錯：這個成本函數滿足 quadrangle inequality，可用 Knuth 的最佳化把 DP 降到 $O(n^2)$。', 'D', 5, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 29, 'essay', 'On the real line, a closed interval $[a, b]$ is said to be ***unit-length*** if $b - a = 1$. Given a set $\{x_1, x_2, \ldots, x_n\}$ of $n$ points on the real line, we say that a set $S$ of unit-length closed intervals ***covers*** $\{x_1, x_2, \ldots, x_n\}$ if each point $x_i$ is contained in some interval of $S$. The problem is to find such an $S$ with minimal size $|S|$. Assume that the given points are sorted as $x_1 \le x_2 \le \ldots \le x_n$. Design an $O(n)$ time algorithm to solve this problem.', '**Greedy**：從最左邊還沒被蓋住的點開始放區間。

```text
UNIT-INTERVALS(x[1..n])      // x 已排序
    S ← ∅, i ← 1
    while i ≤ n
        S ← S ∪ {[x[i], x[i] + 1]}
        end ← x[i] + 1
        while i ≤ n and x[i] ≤ end
            i ← i + 1        // 這些點都被蓋住了
    return S
```

每個點只被掃過一次，時間 $O(n)$。

**正確性（greedy choice）**：最左邊的點 $x_1$ 一定要被某個區間 $[a, a+1]$ 蓋住，且 $a \le x_1$。把它換成 $[x_1, x_1 + 1]$：$x_1$ 左邊沒有點，而右端往右延伸只會蓋住更多點，所以替換後仍是合法解、數量不變。接著對剩下沒被蓋住的點重複同樣的論證（optimal substructure），歸納可得 greedy 的區間數最少。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 30, 'essay', 'Given a set {6.0, 1.1, 2.3, 3.4, 2.5, 1.2, 2.0, 3.3, 5.2, 3.6, 4.7, 4.5} of points on the real line. Find a smallest set of unit-length closed intervals that contains all of the given points.', '先排序：1.1, 1.2, 2.0, 2.3, 2.5, 3.3, 3.4, 3.6, 4.5, 4.7, 5.2, 6.0。

從最左邊未被蓋住的點放一個長度 1 的區間：

| 區間 | 蓋住的點 |
|---|---|
| [1.1, 2.1] | 1.1, 1.2, 2.0 |
| [2.3, 3.3] | 2.3, 2.5, 3.3 |
| [3.4, 4.4] | 3.4, 3.6 |
| [4.5, 5.5] | 4.5, 4.7, 5.2 |
| [6.0, 7.0] | 6.0 |

最少需要 **5** 個區間。由 greedy 的正確性（每個區間都從最左邊未覆蓋的點開始），這已是最少。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 31, 'essay', 'A server has $n$ customers waiting to be served. The service time required by each customer is known in advance; it is $t_i$ minutes for customer $i$. So if, for example, the customers are served in order of increasing $i$, the $i$th customer has to wait $\sum_{j=1}^{i-1} t_j$ minutes. We wish to minimize the total waiting time

$$T = \sum_{i=1}^{n} (\text{time spent waiting by customer } i).$$

(a) Design an algorithm for computing the optimal order in which to process the customers.

(b) Prove your algorithm is correct.', '**(a)** 依服務時間**由短到長**服務（Shortest Processing Time first）：排序 $O(n \log n)$。

**(b)** 若依序服務 $t_{(1)}, t_{(2)}, \ldots, t_{(n)}$，第 $k$ 個服務的顧客的服務時間會讓後面 $n - k$ 個人等待：

$$T = \sum_{k=1}^{n} (n - k)\, t_{(k)}$$

係數 $n-1, n-2, \ldots, 0$ 遞減，所以越早服務的人，時間應該越短。

**Exchange argument**：假設某個最佳順序中有相鄰的兩人 $a$ 在 $b$ 前面，但 $t_a > t_b$。把兩人交換，其他人的等待時間不變；$a$、$b$ 兩人中，原本 $b$ 要多等 $t_a$，交換後變成 $a$ 多等 $t_b$，總等待時間減少 $t_a - t_b > 0$，和最佳矛盾。所以最佳順序中沒有這樣的相鄰逆序對，也就是依服務時間遞增排列。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 32, 'essay', 'Suppose we have a set $S = \{a_1, a_2, \ldots, a_n\}$ of $n$ proposed activities that wish to use a resource. Each activity $a_i$ has a start time $s_i$ and a finish time $f_i$, where $0 \le s_i < f_i < \infty$. We also assume that the activities are sorted in monotonically increasing order of finish time: $f_1 \le f_2 \le \cdots \le f_{n-1} \le f_n$. Two activities $a_i$ and $a_j$ are said to be *compatible* if the intervals $[s_i, f_i)$ and $[s_j, f_j)$ do not overlap. In the activity-selection problem, we wish to select a maximum-size subset of mutually compatible activities. For example, consider the following set $S$ of activities:

| $i$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| $s_i$ | 1 | 2 | 2 | 4 | 6 | 7 | 9 | 9 | 10 | 14 | 15 |
| $f_i$ | 3 | 6 | 7 | 8 | 8 | 11 | 13 | 14 | 15 | 17 | 18 |

In this example, the subset $\{a_3, a_6, a_{10}\}$ consists of mutually compatible activities. However, it is not a maximum subset, since the subset $\{a_1, a_4, a_7, a_{10}\}$ is a largest subset of mutually compatible activities. Show how to solve this problem efficiently and analyze the time complexity of your algorithm.', '**Greedy：每次選最早結束、且和已選活動相容的活動。**

```text
GREEDY-ACTIVITY-SELECTOR(s, f)     // 已依 f 排序
    A ← {a1}, k ← 1
    for m ← 2 to n
        if s[m] ≥ f[k]             // 在上一個選的活動結束後才開始
            A ← A ∪ {am}, k ← m
    return A
```

活動已依結束時間排序，只掃一次，時間 $O(n)$；未排序時加上排序共 $O(n \log n)$。

**範例**：選 $a_1$（結束 3）→ $a_4$（4 ≥ 3，結束 8）→ $a_7$（9 ≥ 8，結束 13）→ $a_{10}$（14 ≥ 13，結束 17），得到 $\{a_1, a_4, a_7, a_{10}\}$，4 個活動。

**正確性**：設 $a_k$ 是最早結束的活動。任何最佳解 $A$ 中最早結束的活動 $a_j$ 都可以換成 $a_k$：因為 $f_k \le f_j$，$a_k$ 和 $A$ 中其他活動仍然相容，數量不變。所以存在包含 $a_k$ 的最佳解，選了 $a_k$ 之後，剩下的問題是「在 $f_k$ 之後開始的活動中再選最多個」，遞迴套用同樣的論證即可。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (6, 6, 33, 'Consider the following problems and algorithms. Each of them can be solved by (or classified as) one of the following design techniques:

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others (none of the above three techniques)

Choose the proper technique for each of the problems (or algorithms).');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Merge sort for sorting problem

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (a)。切成兩半分別排序，再合併。', 'A', 6, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Heap sort for sorting problem.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (d)。Heap sort 靠 heap 這個資料結構反覆取出最大值，不屬於前三種設計技巧。', 'D', 6, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Minimum spanning tree problem.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (c)。Kruskal、Prim 都是 greedy：每次加入目前最輕、且安全（不形成 cycle）的邊。', 'C', 6, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Floyd-Warshall algorithm for all pairs shortest path problem.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (b)。$d^{(k)}[i,j] = \min(d^{(k-1)}[i,j],\ d^{(k-1)}[i,k] + d^{(k-1)}[k,j])$。', 'B', 6, 4);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Finding a maximum independent set in an interval graph.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (c)。interval graph 的最大獨立集就是 activity selection：每次選最早結束的區間。', 'C', 6, 5);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Huffman''s algorithm for Huffman code problem.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (c)。每次合併頻率最小的兩棵樹。', 'C', 6, 6);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Strassen''s matrix multiplication algorithm.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (a)。把矩陣切成四塊，用 7 次子矩陣乘法遞迴計算。', 'A', 6, 7);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Constructing an optimal binary search tree for weighted searching problem, i.e. to minimize the expected searching time.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (b)。$e[i,j] = \min_r (e[i,r-1] + e[r+1,j]) + w(i,j)$。', 'B', 6, 8);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'Longest Common subsequence problem.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (b)。$c[i,j]$ 依 $x_i$ 是否等於 $y_j$ 由 $c[i-1,j-1]$、$c[i-1,j]$、$c[i,j-1]$ 求得。', 'B', 6, 9);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (6, 33, 'choice', 'The Ford-Fulkerson method for maximum flow problem.

(a) Divide and Conquer
(b) Dynamic Programming
(c) Greedy method
(d) Others', '答案是 (d)。Ford-Fulkerson 反覆在 residual network 找 augmenting path（iterative improvement），而且可以透過反向邊「退回」先前的流量，不屬於 greedy。', 'D', 6, 10);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 34, 'essay', 'Given the graph in Fig. 11 and try to find a simple path from node $a$ to node $d$ with the most edges. Does such problem have optimal substructure? Prove, or disprove with a counter example.

```graph
caption Fig. 11
node a 0 0
node b 2 0
node c 0 2
node d 2 2
a -> b
b -> a
a -> c
c -> a
b -> d
d -> b
c -> d
d -> c
```', '**沒有** optimal substructure。

反例：考慮從 $a$ 到 $b$ 的最長簡單路徑 $a \to c \to d \to b$（3 條邊），以及從 $b$ 到 $d$ 的最長簡單路徑 $b \to a \to c \to d$（3 條邊）。

如果有 optimal substructure，把這兩段接起來應該得到經過 $b$ 的、從 $a$ 到 $d$ 的最長路徑，但接起來是

$$a \to c \to d \to b \to a \to c \to d$$

重複經過 $a$、$c$、$d$，根本不是簡單路徑。實際上 $a$ 到 $d$ 的最長簡單路徑是 $a \to b \to d$ 或 $a \to c \to d$（2 條邊），其中的子路徑 $a \to b$ 也不是 $a$ 到 $b$ 的最長簡單路徑。

原因是子問題**不獨立**：一段用掉的頂點，另一段就不能再用。（相對地，最短路徑有 optimal substructure。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 35, 'truefalse', 'True or false, please explain your answer.

Unweighted longest simple path problem has the optimal sub-structure.', '錯。最長簡單路徑的子路徑不一定是子問題的最長簡單路徑；把兩個子問題的最長路徑接起來可能重複經過同一個頂點，不再是簡單路徑（子問題互相不獨立）。

例如在 $a \to b$、$b \to a$、$a \to c$、$c \to a$、$b \to d$、$d \to b$、$c \to d$、$d \to c$ 這個圖中，$a$ 到 $b$ 的最長簡單路徑是 $a \to c \to d \to b$，$b$ 到 $d$ 的是 $b \to a \to c \to d$，接起來重複了 $a$、$c$、$d$。

（最短路徑才有 optimal substructure。）', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 36, 'essay', 'Santa Claus is packing his sleigh with gifts. His sleigh can hold no more than $c$ kilograms. He has $n$ different gifts, and he wants to choose a subset of them to pack in his sleigh. Gift $i$ has utility $u_i$ (the amount of happiness gift $i$ induces in some child) and weight $w_i$. Define the weight and utility of a set of gifts as follows:

- The weight of a set of gifts is the ***sum*** of their weights.
- The utility of a set of gifts is the ***product*** of their utilities.

For example, if Santa chooses two gifts such that $w_1 = 3$, $u_1 = 4$ and $w_2 = 2$, $u_2 = 2$, then the total weight of this set of gifts is 5 kilograms and the total utility of this set of gifts is 8. All numbers mentioned are positive integers and for each gift $i$, $w_i \le c$. Your job is to devise an algorithm that lets Santa maximize the utility of the set of gifts he packs in his sleigh without exceeding its capacity $c$.

(a) A greedy algorithm for this problem takes the gifts in order of increasing weight until the sleigh can hold no more gifts. Give a small example to demonstrate that the greedy algorithm does not generate an optimal choice of gifts.

(b) Let $H(k, x)$ be the maximal achievable utility if the gifts are drawn from 1 through $k$ (where $k \le n$) and weigh at most $x$ kilograms. Give a recurrence of $H(k, x)$ that can be used in a dynamic program to compute the maximum utility of a set of gifts that Santa can pack in his sleigh. Remember to evaluate the base cases for your recurrence.', '**(a)** $c = 3$，禮物 1：$w_1 = 1$、$u_1 = 1$；禮物 2：$w_2 = 3$、$u_2 = 10$。

greedy 先拿最輕的禮物 1，之後禮物 2 放不下（$1 + 3 > 3$），utility 為 1；最佳解是只拿禮物 2，utility 為 10。

**(b)** 和 0/1 knapsack 相同的結構，只是把「加價值」換成「乘 utility」：

$$
H(k, x) =
\begin{cases}
1 & k = 0 \quad (\text{空集合的乘積為 } 1) \\
H(k-1, x) & k \ge 1,\ w_k > x \\
\max\left(H(k-1, x),\ u_k \cdot H(k-1, x - w_k)\right) & k \ge 1,\ w_k \le x
\end{cases}
$$

答案是 $H(n, c)$。因為所有 $u_i$ 都是正整數，乘上正數保持大小關係，optimal substructure 成立。表有 $(n+1)(c+1)$ 格，時間 $O(nc)$。

（若規定至少要拿一個禮物，或 $u_i$ 可能小於 1，基底與遞迴式要另外處理；本題 $u_i \ge 1$，多拿禮物不會讓乘積變小。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 37, 'choice', 'Given two sequences ABACBACBBAA and BDABCBACBDA, what is the length of the LCS (Longest Common Subsequence) of these two sequences?

(a) 5
(b) 6
(c) 7
(d) 8
(e) 9', '答案是 (d) 8。

用 $c[i,j]$ 的 DP 表計算（$11 \times 11$），最後一格為 8。一組 LCS 是 **ABCBACBA**：

- ABACBACBBAA：**A**·**B**·A·**C**·**B**·**A**·**C**·**B**·B·**A**·A
- BDABCBACBDA：B·D·**A**·**B**·**C**·**B**·**A**·**C**·**B**·D·**A**', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (6, 38, 'essay', 'The goal of this problem is to transform the following sequence of shapes into another sequence of shapes so that the total cost is minimized.

```shapes
□○△□△□△□○△
```

The rules of transformation are shown below. For example, if you do not replace anything, the total cost is $6 + 3 + 2 + 6 + 2 + 6 + 2 + 6 + 3 + 2 = 38$. Note that you can choose not to replace a shape if the total cost can be minimized. Also, a rule of transformation can be applied more than once.

Shape cost: □ = 6, ○ = 3, △ = 2.

| rule | shapes before transformation | cost before | cost after |
|---|---|---|---|
| #1 | □○ | 9 | 7 |
| #2 | □△ | 8 | 7 |
| #3 | ○△ | 5 | 4 |
| #4 | △□ | 8 | 6 |
| #5 | □○△ | 11 | 8 |
| #6 | □△□ | 14 | 12 |
| #7 | △□△ | 10 | 7 |

Each rule replaces the consecutive shapes on the left with a single new shape whose cost is given in the last column.

(a) Write down the minimum total cost after transforming the given sequence.

(b) Following (a), write down the applied rules of transformation from left to the sequence to right of the sequence.', '令序列為 $s_1 \ldots s_{10}$ = □ ○ △ □ △ □ △ □ ○ △，$F(i)$ 為前 $i$ 個圖形的最小成本：

$$F(0) = 0, \qquad F(i) = \min\Big(F(i-1) + \text{cost}(s_i),\ \min_{\text{rule } r \text{ 結尾於 } i} F(i - |r|) + \text{cost}(r)\Big)$$

**(a)** 最小總成本為 **28**。

**(b)** 由左到右套用 **#1、#4、#7、#5**：

| 片段 | □○ | △□ | △□△ | □○△ |
|---|---|---|---|---|
| 規則 | #1 | #4 | #7 | #5 |
| 成本 | 7 | 6 | 7 | 8 |

$7 + 6 + 7 + 8 = 28$。這是唯一的最佳解。

（題目原文寫「不轉換時成本為 6 + 3 + 2 + 6 + 2 + 6 + 2 + 6 + 4 = 37」，與圖中 10 個圖形不符，依圖應為 38。）', NULL);

INSERT INTO question_groups (id, chapter_id, number, content) VALUES (7, 7, 1, 'Let $G$ be a connected simple undirected graph of at least 6 nodes, and let $T$ be a BFS tree of $G$ rooted at node $r$. Answer the following questions.');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 1, 'choice', 'If $(x, y)$ is an edge in $G$ and $x$ has depth 2 in $T$, then $y$ may have depth \_\_\_\_\_ in $T$.

(a) 0
(b) 1
(c) 2
(d) 3
(e) 4', '答案是 (b)(c)(d)。

BFS tree 的性質：無向圖中每條邊兩端的深度差最多 1。$x$ 深度 2，所以 $y$ 的深度可能是 1、2、3。深度 0 只有 $r$ 本身，若 $y = r$，$x$ 就會是 $r$ 的鄰居、深度為 1，矛盾。', 'BCD', 7, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 1, 'choice', 'If nodes $x$ and $y$ both have depth 2 in $T$ and $x \neq y$, then shortest path (in terms of the number of edges) that connects $x$ and $y$ may have \_\_\_\_\_ edges.

(a) 0
(b) 1
(c) 2
(d) 3
(e) 4', '答案是 (b)(c)(d)(e)。

- 1：$x$、$y$ 之間有邊。
- 2：有共同的鄰居（例如同一個 parent）。
- 3：$x$ 的 parent 和 $y$ 的 parent 相鄰。
- 4：最遠經過 root：$x \to p_x \to r \to p_y \to y$，所以不會超過 4。

$x \ne y$，所以不可能是 0。', 'BCDE', 7, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 1, 'choice', 'If node $r$ (the root of $T$) has degree 5 in $G$, then $r$ may have degree \_\_\_\_\_ in $T$.

(a) 1
(b) 2
(c) 3
(d) 4
(e) 5', '答案是 (e) 5。

BFS 從 $r$ 開始時，$r$ 的所有鄰居都還沒被發現，會全部被 $r$ 發現、成為 $r$ 的子節點。所以 $r$ 在 BFS tree 中的 degree 一定等於它在 $G$ 中的 degree。（DFS tree 就不一定。）', 'E', 7, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 2, 'essay', 'Give an $O(|V|(|E| + |V|))$-time algorithm for computing the transitive closure of a directed graph $G = (V, E)$', '**從每個頂點各做一次 BFS（或 DFS）。**

```text
TRANSITIVE-CLOSURE(G)
    for each u ∈ V
        T[u][v] ← 0 for all v
        BFS(G, u)                 // 或 DFS
        for each v reached from u
            T[u][v] ← 1
    return T
```

從 $u$ 出發能走到的頂點，就是 $T[u][\cdot] = 1$ 的那些。每次 BFS 花 $O(V + E)$，做 $|V|$ 次，總共 $O(V(V + E))$。

（Floyd-Warshall 風格的做法是 $O(V^3)$，稀疏圖時 BFS 的做法比較快。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 3, 'essay', 'The ***diameter*** of a tree $T = (V, E)$ is defined as $\max_{u, v \in V} \delta(u, v)$, that is, the largest of all shortest-path distances in the tree. Give an efficient algorithm to compute the diameter of a tree, and analyze the running time of your algorithm.', '**做兩次 BFS（或 DFS）：**

1. 從任意頂點 $s$ 做 BFS，找出離 $s$ 最遠的頂點 $u$。
2. 從 $u$ 做 BFS，找出離 $u$ 最遠的頂點 $v$。
3. $\delta(u, v)$ 就是直徑。

**正確性**：可以證明第 1 步找到的 $u$ 一定是某條最長路徑的端點。假設直徑是 $a$–$b$，從 $s$ 出發最遠的點 $u$ 若不是某條直徑的端點，可以把 $s \to u$ 的路徑和 $a$–$b$ 比較，推出存在比 $a$–$b$ 更長的路徑，矛盾。既然 $u$ 是直徑的端點，從 $u$ 出發的最遠距離就是直徑。

**時間**：樹有 $|E| = |V| - 1$，每次 BFS 是 $O(V)$，總共 $O(V)$。

另一個做法：以任一點為根做 DFS，對每個節點算出往下的最深兩條路徑長度 $h_1 \ge h_2$，直徑是所有節點中 $h_1 + h_2$ 的最大值，同樣 $O(V)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 4, 'essay', 'Give an algorithm that determines whether or not a given undirected graph $G = (V, E)$ contains a cycle. Your algorithm should run in $O(V)$ time, independent of $|E|$.', '**用 DFS，遇到 back edge 就停。**

無向圖的 DFS 只有 tree edge 和 back edge 兩種邊；出現 back edge（走到已經拜訪過、而且不是自己 parent 的頂點）就代表有 cycle。

```text
HAS-CYCLE(G)
    for each u ∈ V: visited[u] ← false
    for each u ∈ V
        if not visited[u] and DFS(u, NIL) return true
    return false

DFS(u, parent)
    visited[u] ← true
    for each v ∈ Adj[u]
        if not visited[v]
            if DFS(v, u) return true
        else if v ≠ parent
            return true            // back edge
    return false
```

**為什麼是 $O(V)$**：沒有 cycle 的無向圖是 forest，最多只有 $|V| - 1$ 條邊。DFS 每檢查一條邊，若不是 tree edge 就立刻回傳 true；tree edge 最多 $|V| - 1$ 條。所以在找到 cycle 或結束之前，最多檢查 $O(V)$ 條邊，與 $|E|$ 無關。

（也可以先數邊數：若 $|E| \ge |V|$ 必有 cycle；否則 $|E| < |V|$，直接 DFS 也是 $O(V)$。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 5, 'essay', 'Given a directed graph $G$ where vertex $u$ (in $G$) has at least one path to any other vertex (in $G$), the following pseudocode is designed to output an acyclic graph. However, in Lines 8, 10, 11, and 14, each of A, B, C, and D should be 0, 1, or 2. Write down the correct values of A, B, C, and D so that the pseudocode can successfully output an acyclic graph.

```text
1   Cycle-Removal(G, u)
2       Initialize S as a stack
3       Label all vertices in G as Type-0
4       Label u as Type-1
5       S.push(u)
6       while S is not empty
7           v = top vertex of S   // Comment: not S.pop() here
8           if v has a Type-A neighbor w in G
9               Remove (v, w) from G
10          else if v a Type-B neighbor w in G
11              Label w as Type-C
12              S.push(w)
13          else
14              Label v as Type-D
15              S.pop()
16          end if
17      end while
18      output G
```', '**A = 1、B = 0、C = 1、D = 2**

這是用 stack 實作的 DFS，三種 Type 就是 DFS 的三種顏色：

- Type-0（white）：還沒拜訪；
- Type-1（gray）：在 stack 上，正在拜訪；
- Type-2（black）：已經拜訪完。

第 8 行：若 $v$ 有 Type-1 的鄰居 $w$，$(v, w)$ 就是 back edge，會形成 cycle，把它刪掉。第 10–12 行：有 Type-0 的鄰居就往下走，把 $w$ 標成 Type-1 並 push。第 14 行：沒有鄰居可走，$v$ 拜訪完畢，標成 Type-2 並 pop。

刪掉所有 back edge 後，DFS 只剩 tree、forward、cross edge，圖就沒有 cycle 了。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 6, 'truefalse', 'True or false, please explain your answer.

In an undirected graph, we can apply the Depth-First-Search algorithm (DFS) to get tree edges and cross edges.', '錯。無向圖的 DFS 只會產生 **tree edge** 和 **back edge**，不會有 forward edge 和 cross edge。

假設 $(u, v)$ 是 cross edge，且 $u$ 先被發現。$u$ 還是 gray 時，DFS 一定會從 $u$ 檢查到 $(u, v)$；此時 $v$ 若是 white，$(u,v)$ 會成為 tree edge，所以 $v$ 一定在 $u$ 完成之前就被發現，成為 $u$ 的後代，不可能是 cross edge。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 7, 'truefalse', 'True or false, please explain your answer.

If we first apply the topology sort to a directed graph and then run the DFS algorithm on this graph, no back edges can be obtained.', '對。能做 topological sort 代表這個圖是 DAG（有向無環圖）。而一個有向圖在 DFS 時出現 back edge，若且唯若圖中有 cycle。DAG 沒有 cycle，所以不論從哪裡開始、以什麼順序做 DFS，都不會得到 back edge。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 8, 'essay', 'Let $T$ be a binary tree rooted at $r$ with vertex set $V$ and edge set $E$. Suppose it is represented using adjacency list format. If node $u$ is an ancestor of $v$, there is a path from $r$ to $v$ passing through $u$. Consider the function $ancestor(u, v)$ which return TRUE if $u$ is an ancestor of $v$ and FALSE otherwise. In order to have this function run in $O(1)$ time, we are asked to design an algorithm to preprocess the tree. Please provide a linear time, i.e., $O(|V| + |E|)$ time, algorithm for this preprocess.', '**從 $r$ 做一次 DFS，記錄每個節點的 discovery time $d$ 和 finishing time $f$。**

```text
PREPROCESS(T, r)
    time ← 0
    DFS-VISIT(r)

DFS-VISIT(u)
    time ← time + 1, d[u] ← time
    for each child v of u
        DFS-VISIT(v)
    time ← time + 1, f[u] ← time

ANCESTOR(u, v)
    return d[u] ≤ d[v] and f[v] ≤ f[u]
```

由 DFS 的 **parenthesis theorem**：$u$ 是 $v$ 的祖先，若且唯若 $[d[v], f[v]]$ 包含在 $[d[u], f[u]]$ 裡。

前處理是一次 DFS，$O(V + E)$；之後每次查詢只比較兩組數字，$O(1)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 9, 'essay', 'What is a topological sort (or topological ordering) of a directed acyclic graph?', '對 DAG $G = (V, E)$ 的所有頂點排出一個線性順序，使得每條邊 $(u, v) \in E$ 中，$u$ 都排在 $v$ 前面。

可以想成把所有頂點排成一列，所有的邊都由左指向右。只有 DAG 才有 topological order（有 cycle 時不可能）；順序不一定唯一。常見用途是排出有先後相依關係的工作順序。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 10, 'essay', 'Describe a linear time $O(|V| + |E|)$ algorithm for the topological sort of a graph $G = (V, E)$ using the depth first search implementation.', '```text
TOPOLOGICAL-SORT(G)
    L ← empty linked list
    對 G 做 DFS
    每個頂點完成(finish,變成 black)時,把它插到 L 的最前面
    return L
```

也就是依 finishing time **由大到小**排列。

**正確性**：對任一條邊 $(u, v)$，DAG 的 DFS 沒有 back edge，所以 $v$ 不會是 gray：

- $v$ 是 white：$v$ 成為 $u$ 的後代，會先完成，$f[v] < f[u]$；
- $v$ 是 black：$v$ 已經完成，$f[v] < f[u]$。

所以 $u$ 一定排在 $v$ 前面。

**時間**：DFS 是 $O(V + E)$，每個頂點插到 list 前端是 $O(1)$，總共 $O(V + E)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 11, 'essay', 'Consider a DFS (Depth First Search) on the directed graph $G$ in Figure 1. Assume that the DFS considers the vertices in alphabetical order, and each adjacency list in the representation of the graph is ordered alphabetically. So, the DFS starts with vertex $q$. Please answer the following questions.

```graph
caption Figure 1. A directed graph G
node q 1.6 0.9
node y 3.7 1.1
node r 5 0
node u 5 1.9
node t 2.6 2
node s 0.4 2.4
node x 2.6 3.3
node v 0 3.6
node w 1.4 3.6
node z 2.6 4.6
r -> y
r -> u
u -> y
y -> q
q -> s
q -> w
q -> t
t -> y
t -> x
s -> v
v -> w
w -> s
x -> z
z -> x
```

(1) Please list the vertices according to the order of the DFS.

(2) How many DF-Trees for the DFS?

(3) How many strongly connected components are there in $G$?', '**(1)** 拜訪順序：**q, s, v, w, t, x, z, y, r, u**

- 從 $q$ 開始，鄰居依字母順序是 $s, t, w$。
- $q \to s \to v \to w$，$w$ 的鄰居 $s$ 已拜訪，退回。
- 回到 $q$，下一個是 $t$：$t \to x \to z$（$z \to x$ 已拜訪），退回 $t$，再走 $t \to y$（$y \to q$ 已拜訪）。
- 回到 $q$，$w$ 已拜訪，第一棵樹結束。
- 下一個未拜訪的是 $r$：$r \to u$（$u \to y$ 已拜訪），$r \to y$ 已拜訪。

**(2)** 2 棵：$\{q, s, v, w, t, x, z, y\}$ 和 $\{r, u\}$。

**(3)** 5 個：$\{q, t, y\}$（$q \to t \to y \to q$）、$\{s, v, w\}$（$s \to v \to w \to s$）、$\{x, z\}$、$\{r\}$、$\{u\}$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 12, 'essay', 'A directed graph $G = (V, E)$ is *semiconnected* if, for all pairs of vertices $u, v \in V$, $u$ is reachable from $v$ through a directed path, or $v$ is reachable from $u$ through a directed path. Give a linear-time algorithm to determine whether or not $G$ is semiconnected.', '1. 求出 $G$ 的 strongly connected components，並建出 component graph $G^{SCC}$（每個 SCC 縮成一點，是一個 DAG）。$O(V + E)$。
2. 對 $G^{SCC}$ 做 topological sort，得到 $C_1, C_2, \ldots, C_k$。$O(V + E)$。
3. 檢查每一對相鄰的 $C_i, C_{i+1}$ 之間是否都有邊 $(C_i, C_{i+1})$。全部都有就是 semiconnected，否則不是。$O(V + E)$。

**正確性**：同一個 SCC 內的頂點互相可達。不同 SCC 之間，$G$ 是 semiconnected 若且唯若 $G^{SCC}$ 中任兩點都有單向可達關係，也就是 $G^{SCC}$ 有一條經過所有頂點的路徑（DAG 的 Hamiltonian path）。DAG 若有 Hamiltonian path，一定就是唯一的 topological order 依序連起來，所以只要檢查相鄰兩個 component 之間有沒有邊。

總時間 $O(V + E)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 13, 'truefalse', 'True or false. If the statement is false, correct the wrong part.

Using depth first search to explore a graph will also give you the shortest path from the starting node.', '錯。應改為 **breadth first search**：在沒有權重（或權重都相同）的圖上，BFS 依距離一層一層往外拜訪，BFS tree 上從起點到每個頂點的路徑就是最短路徑。DFS 會先沿一條路走到底，找到的路徑不一定最短。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 14, 'essay', '(a) Continue the graph search in Fig. 13.1 and Fig. 13.2, and draw the resulted trees;

(b) What are the names of the approaches?

(c) Perform topological sort both Fig. 13.1 and Fig. 13.2. Write down their results if doable. If not, explain why.

```graph
caption Fig. 13.1
node a 0 0 "3/"
node b 2 0 "2/"
node c 4 0 "1/"
node d 0 2 "4/" below
node e 2 2 "/" below
node f 4 2 "/" below
b -> a
c -> b
a -> d
d -> b
b -> e
c -> e
e -> d
f -> e
f -> c
---
caption Fig. 13.2
node a 0 0 "0"
node b 2 0 "∞"
node c 4 0 "∞"
node d 0 2 "∞" below
node e 2 2 "∞" below
node f 4 2 "∞" below
a -- b
a -- d
b -- e
e -- c
e -- f
c -- f
```', '**(b)** Fig. 13.1 節點上標的是 discovery／finishing time，是 **DFS**；Fig. 13.2 標的是從 $a$ 出發的距離，是 **BFS**。

**(a)** Fig. 13.1 的 DFS 已經走到 $c \to b \to a \to d$（時間 1–4）：

- $d$ 的鄰居 $b$ 是 gray（back edge），$d$ 完成：4/5。
- 回到 $a$，完成：3/6。
- 回到 $b$，下一個鄰居 $e$：$e$ 發現於 7，$e \to d$ 已完成，$e$ 完成：7/8。
- $b$ 完成：2/9；$c$ 的另一個鄰居 $e$ 已完成，$c$ 完成：1/10。
- 剩下 $f$：發現於 11，鄰居 $c$、$e$ 都已完成，$f$ 完成：11/12。

結果：$a$ 3/6、$b$ 2/9、$c$ 1/10、$d$ 4/5、$e$ 7/8、$f$ 11/12。DFS forest 有兩棵樹：

```graph
caption DFS forest（粗線為 tree edge）
node a 0 0 "3/6"
node b 2 0 "2/9"
node c 4 0 "1/10"
node d 0 2 "4/5" below
node e 2 2 "7/8" below
node f 4 2 "11/12" below
c -> b bold
b -> a bold
a -> d bold
b -> e bold
```

Fig. 13.2 的 BFS 從 $a$ 開始：$b$、$d$ 距離 1；$e$（由 $b$）距離 2；$c$、$f$（由 $e$）距離 3。BFS tree 的邊是 $a$–$b$、$a$–$d$、$b$–$e$、$e$–$c$、$e$–$f$。

```graph
caption BFS tree（粗線）
node a 0 0 "0"
node b 2 0 "1"
node c 4 0 "3"
node d 0 2 "1" below
node e 2 2 "2" below
node f 4 2 "3" below
a -- b bold
a -- d bold
b -- e bold
e -- c bold
e -- f bold
c -- f
```

**(c)** 兩個都**不能**做 topological sort：

- Fig. 13.1 有 cycle $a \to d \to b \to a$（DFS 中的 $(d, b)$ 是 back edge），topological sort 只適用於 DAG。
- Fig. 13.2 是無向圖，邊沒有方向，topological order 沒有定義。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 15, 'truefalse', 'Given an unweighted, undirected graph $G = (V, E)$ and two vertices $u, v \in V$, breadth-first search can be applied to find the shortest path between $u$ and $v$ or whether no such path exists.', '對。從 $u$ 做 BFS，頂點依距離 $0, 1, 2, \ldots$ 的順序被發現，$v$ 被發現時 BFS tree 上 $u$ 到 $v$ 的路徑就是最短路徑；$v$ 沒有被發現就代表兩者不連通。時間 $O(V + E)$。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 16, 'essay', 'Write the breadth first spanning tree starting at node 0 (visit the smaller number first).

```graph
node 0 2 0
node 1 0.6 1.6
node 4 4.2 1.1
node 2 3 2
node 6 0 4
node 5 3 3.3
node 7 5 3.2
node 3 2.2 5
0 -- 1
0 -- 2
0 -- 3
2 -- 4
2 -- 5
2 -- 6
4 -- 7
5 -- 7
6 -- 3
```', 'BFS 從 0 開始，queue 的變化：

| 取出 | 新發現的頂點 | queue |
|---|---|---|
| 0 | 1, 2, 3 | 1, 2, 3 |
| 1 | — | 2, 3 |
| 2 | 4, 5, 6 | 3, 4, 5, 6 |
| 3 | —（6 已發現） | 4, 5, 6 |
| 4 | 7 | 5, 6, 7 |
| 5, 6, 7 | — | |

拜訪順序 0, 1, 2, 3, 4, 5, 6, 7。BFS tree 的邊：0–1、0–2、0–3、2–4、2–5、2–6、4–7。

```graph
node 0 2 0
node 1 0.6 1.6
node 4 4.2 1.1
node 2 3 2
node 6 0 4
node 5 3 3.3
node 7 5 3.2
node 3 2.2 5
0 -- 1 bold
0 -- 2 bold
0 -- 3 bold
2 -- 4 bold
2 -- 5 bold
2 -- 6 bold
4 -- 7 bold
5 -- 7
6 -- 3
```', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 17, 'essay', 'Find the Breadth-First-Search tree of the following graph. The starting vertex is $a$.

```graph
node a 0 0
node b 2 0
node c 0 1.6
node d 2 1.6
node e 3.4 0
node f 5 0
node g 3.4 1.6
node h 5 1.6
a -- b
a -- c
b -- c
b -- d
c -- d
d -- e
e -- f
e -- g
f -- g
f -- h
g -- h
```', '依字母順序拜訪鄰居：

| 距離 | 頂點 | 由誰發現 |
|---|---|---|
| 0 | $a$ | |
| 1 | $b$、$c$ | $a$ |
| 2 | $d$ | $b$ |
| 3 | $e$ | $d$ |
| 4 | $f$、$g$ | $e$ |
| 5 | $h$ | $f$ |

BFS tree 的邊：$a$–$b$、$a$–$c$、$b$–$d$、$d$–$e$、$e$–$f$、$e$–$g$、$f$–$h$。

```graph
node a 0 0
node b 2 0
node c 0 1.6
node d 2 1.6
node e 3.4 0
node f 5 0
node g 3.4 1.6
node h 5 1.6
a -- b bold
a -- c bold
b -- c
b -- d bold
c -- d
d -- e bold
e -- f bold
e -- g bold
f -- g
f -- h bold
g -- h
```', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 18, 'truefalse', 'True or false. If the statement is false, correct the wrong part.

Breadth-first search can explore all the edges in a graph $G$ and classify them.', '錯。應改為 **Depth-first search**：DFS 會檢查每一條邊，並依據走到時對方頂點的顏色與 discovery／finishing time，把邊分成 tree、back、forward、cross 四類，用來判斷 cycle、做 topological sort、求 SCC 等。

（BFS 雖然也會檢查所有可達的邊，但只能分辨 tree edge 與非 tree edge，沒有 DFS 那樣完整的分類；考試中這題的標準答案是改成 DFS。）', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 19, 'essay', 'Often there are multiple shortest paths between two vertices of a graph. Design a polynomial-time algorithm for the following task:

Input: An undirected graph $G$, where all edges have the same length, and vertices $v$ and $w$ in $G$.

Output: The number of distinct shortest paths from $v$ to $w$.', '**BFS，順便累計路徑數。**

```text
COUNT-SHORTEST-PATHS(G, v, w)
    for each u: dist[u] ← ∞, cnt[u] ← 0
    dist[v] ← 0, cnt[v] ← 1
    Q ← {v}
    while Q not empty
        u ← DEQUEUE(Q)
        for each x ∈ Adj[u]
            if dist[x] = ∞                  // 第一次發現
                dist[x] ← dist[u] + 1
                cnt[x] ← cnt[u]
                ENQUEUE(Q, x)
            else if dist[x] = dist[u] + 1   // 另一條一樣短的路
                cnt[x] ← cnt[x] + cnt[u]
    return cnt[w]
```

到 $x$ 的最短路徑，最後一步一定來自距離 $\text{dist}[x] - 1$ 的鄰居 $u$，所以

$$\text{cnt}[x] = \sum_{u \in \text{Adj}[x],\ \text{dist}[u] = \text{dist}[x]-1} \text{cnt}[u]$$

BFS 依距離由小到大處理，處理 $u$ 時 $\text{cnt}[u]$ 已經是最終值。時間 $O(V + E)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 20, 'essay', 'Consider the following undirected graph $G = (V, E)$.

```graph
node n_1 2.5 0
node n_2 0 2.2
node n_3 2.5 2.2
node n_4 5 2.2
node n_5 1.2 4.2
node n_6 3.8 4.2
n_1 -- n_2 30
n_1 -- n_4 25
n_2 -- n_3 5
n_2 -- n_5 20
n_3 -- n_4 50
n_3 -- n_5 35
n_3 -- n_6 15
n_4 -- n_6 40
n_5 -- n_6 10
```

Starting from $n_1$, find the Depth-First Search (DFS) traversal sequence of $G$ (the priority of node is inversely proportional to the weight of incident edge).', 'priority 與邊的權重成反比，也就是**優先走權重小的邊**。

- $n_1$：鄰居 $n_4$(25)、$n_2$(30) → 走 $n_4$
- $n_4$：$n_6$(40)、$n_3$(50) → 走 $n_6$
- $n_6$：$n_5$(10)、$n_3$(15) → 走 $n_5$
- $n_5$：$n_2$(20)、$n_3$(35) → 走 $n_2$
- $n_2$：$n_3$(5) → 走 $n_3$
- $n_3$：鄰居都已拜訪，一路退回，結束

DFS 順序：**$n_1, n_4, n_6, n_5, n_2, n_3$**', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 21, 'essay', 'Consider the following flow network, where the integer on each arc indicates its capacity and the numbers in the circles are labels of the nodes. Node 0 is the source and node 5 is the sink. (The bottom-right node is unlabeled in the original figure; it is labeled 4 here.)

```graph
node 0 0 1.5
node 1 2 0
node 2 2 3
node 3 5 0
node 4 5 3
node 5 7 1.5
0 -> 1 11
0 -> 2 12
2 -> 1 1
1 -> 3 12
2 -> 4 11
4 -> 3 7
3 -> 5 19
4 -> 5 4
```

(a) Use Edmonds-Karp algorithm to find the maximum flow. Illustrate your answer step by step for the first 5 iterations. You should show the residual networks and the corresponding flows starting with the initial flow 0.

(b) Find a minimum cut.', '**(a)** Edmonds-Karp 每次用 BFS 找邊數最少的 augmenting path（同層依編號由小到大）。只要 4 次就結束，最大流 **23**。

| 次數 | augmenting path | 瓶頸 | 累計流量 | 飽和的邊 |
|---|---|---|---|---|
| 1 | 0 → 1 → 3 → 5 | 11 | 11 | 0→1 |
| 2 | 0 → 2 → 4 → 5 | 4 | 15 | 4→5 |
| 3 | 0 → 2 → 1 → 3 → 5 | 1 | 16 | 2→1、1→3 |
| 4 | 0 → 2 → 4 → 3 → 5 | 7 | 23 | 0→2、2→4、4→3、3→5 |

每次增流後 residual network 的變化（$c_f$ 為剩餘容量，括號內為反向邊）：

- 第 1 次後：$c_f(0,1) = 0$ (11)、$c_f(1,3) = 1$ (11)、$c_f(3,5) = 8$ (11)。
- 第 2 次後：$c_f(0,2) = 8$ (4)、$c_f(2,4) = 7$ (4)、$c_f(4,5) = 0$ (4)。
- 第 3 次後：$c_f(0,2) = 7$、$c_f(2,1) = 0$ (1)、$c_f(1,3) = 0$ (12)、$c_f(3,5) = 7$ (12)。
- 第 4 次後：$c_f(0,2) = 0$ (12)、$c_f(2,4) = 0$ (11)、$c_f(4,3) = 0$ (7)、$c_f(3,5) = 0$ (19)。

此時從 0 出發的邊都沒有剩餘容量，找不到 augmenting path，演算法結束（不需要第 5 次）。最後的流量：

```graph
caption 最大流（流量/容量）
node 0 0 1.5
node 1 2 0
node 2 2 3
node 3 5 0
node 4 5 3
node 5 7 1.5
0 -> 1 11/11 bold
0 -> 2 12/12 bold
2 -> 1 1/1 bold
1 -> 3 12/12 bold
2 -> 4 11/11 bold
4 -> 3 7/7 bold
3 -> 5 19/19 bold
4 -> 5 4/4 bold
```

**(b)** 最後在 residual network 中從 0 能走到的頂點只有 $S = \{0\}$，所以最小割是

$$(S, T) = (\{0\},\ \{1, 2, 3, 4, 5\}), \qquad c(S,T) = 11 + 12 = 23$$

等於最大流，符合 max-flow min-cut theorem。（$\{3\to5,\ 4\to5\}$ 的容量也是 $19 + 4 = 23$，也是一個最小割。）', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (8, 7, 22, 'Let $G = (V, E)$ be a connected flow network with source $s$, sink $t$, and an integer capacity $c(e)$ on each edge $e \in E$. Let $C$ be the maximum capacity of the edges. Consider the following proposed algorithm.

**Algorithm 3**: Proposed_Max_Flow($G, s, t$)

```text
1   C = max_{e∈E} c(e);
2   initialize flow f = 0;
3   K = 2^⌊lg C⌋;
4   while K ≥ 1 do
5       while there exists an augmenting path p of capacity at least K do
6           augment f along p;
7       end
8       K = K / 2;
9   end
10  return f;
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 22, 'choice', 'Which of the following statements are (or is) true?

(a) The capacity of a minimum cut is unique.
(b) The minimum cut is not unique.
(c) The minimum cut has capacity at most $C|E|$
(d) It takes $O(V)$ time to find an augmenting path of capacity at least $K$, if one exists.
(e) The inner while loop lines 5-6 is executed $VE$ times for each $K$.', '答案是 (a)(c)。

- (a) 對：最小割的**容量**就是最大流的值，是唯一的。
- (b) 錯：最小割可能唯一，也可能不唯一，不能說一定不唯一。
- (c) 對：任何割最多包含 $|E|$ 條邊，每條容量不超過 $C$。
- (d) 錯：只考慮容量 $\ge K$ 的邊做 BFS／DFS，需要 $O(E)$。
- (e) 錯：可以證明每個 $K$（scaling phase）內最多增流 $O(E)$ 次（每個 phase 開始時剩餘的流量不超過 $2K|E|$，每次至少增加 $K$）。', 'AC', 8, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 22, 'choice', 'The running time of the proposed algorithm is \_\_\_\_\_.

(a) $O(VE^2)$
(b) $O(V^2E)$
(c) $O(VE \lg C)$
(d) $O(E^2 \lg C)$
(e) $O(E \lg C)$', '答案是 (d) $O(E^2 \lg C)$。

這是 capacity scaling。$K$ 從 $2^{\lfloor \lg C \rfloor}$ 一路減半到 1，共 $O(\lg C)$ 個 phase；每個 phase 最多增流 $O(E)$ 次，每次找路徑 $O(E)$，總共 $O(E^2 \lg C)$。', 'D', 8, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 22, 'choice', 'Which of the following statements are (or is) true?

(a) If all the edge capacities are different, then there is a unique minimum cut.
(b) If all the edge capacities are different, then there is a unique set of edge flows that gives the maximum flow value.
(c) When we cannot find an augmenting path, let $S$ be the set of $s$ and the nodes reachable from $s$ in the residual flow network. Then $S$ and $V \setminus S$ form a minimum cut.
(d) Let $(S, T)$ be a minimum cut corresponding to a maximum flow of $G$. Then all the edges from $S$ to $T$ have zero residual capacity.
(e) With integral capacity on each edge, a maximum flow may have non-integral flow on some edge(s).', '答案是 (c)(d)(e)。

- (a) 錯：反例 $s \to a$ (3)、$a \to b$ (1)、$a \to t$ (2)、$b \to t$ (5)，容量都不同，但 $\{s \to a\}$ 和 $\{a \to b, a \to t\}$ 都是容量 3 的最小割。
- (b) 錯：反例 $s \to a$ (5)、$s \to b$ (6)、$a \to c$ (7)、$b \to c$ (8)、$c \to t$ (9)，最大流 9，但經過 $a$、$b$ 的分配方式有很多種。
- (c) 對：這正是 max-flow min-cut theorem 證明中構造最小割的方法。
- (d) 對：最大流會讓最小割上從 $S$ 到 $T$ 的邊全部飽和（剩餘容量為 0）。
- (e) 對：一定**存在**整數的最大流，但也**可能**有非整數的最大流，例如 (b) 的反例中讓 $a$、$b$ 各走 4.5。', 'CDE', 8, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 23, 'essay', 'A tree is a connected undirected graph $G = (V, E)$ which contains no cycles. Many problems can be solved efficiently in trees. For example, it takes super-linear time to solve the maximum matching (a matching is a set of edges without common vertices) problem in general graphs or bipartite graphs. However, in trees, the problem can be solved in linear time. In the input file, each tree is given in several lines. The first line contains an integer $n$ indicating the number of vertices (denoted by numbers $1, 2, \ldots, n$) in the tree. The following $n - 1$ lines contain the edges given by a pair of vertex numbers (recall that each tree with $n$ vertices has exactly $n - 1$ edges), which are separated by a space.

(1) "Do not assume the input is always valid." It is a good advice for programmers. For example, consider the following input:

```text
5
1 2
2 3
1 3
4 5
```

The input indicates that there is a graph with 5 vertices and 4 edges. Note that this graph is not a tree because it is not connected and has a cycle. Design an $O(n)$ time algorithm to detect whether the given input represents a tree.

(2) Argue that the following observation is correct: For each leaf $v$ and the only edge $(u, v)$ incident to it, there exists a maximum matching $M \subseteq E$ such that $(u, v) \in M$.

(3) Based on the observation in (2), give a $O(n)$ time algorithm to solve the maximum matching problem in tree, and what mechanisms are used in its implementation to achieve the linear running time.', '**(1)** 先確認剛好讀到 $n - 1$ 條邊、頂點編號都在 $1..n$。建 adjacency list，從頂點 1 做 BFS／DFS，檢查是否拜訪到全部 $n$ 個頂點。

$n$ 個頂點、$n - 1$ 條邊的圖，**連通**若且唯若它是樹（不會有 cycle）。所以只要邊數正確又連通就是樹。BFS 的時間是 $O(n + (n-1)) = O(n)$。（也可以用 union-find：每加一條邊若兩端已在同一集合就有 cycle。）

**(2)** 設 $M$ 是任一最大匹配。

- 若 $(u, v) \in M$，結論成立。
- 若 $v$ 沒被匹配：$u$ 一定被匹配（否則 $M \cup \{(u,v)\}$ 更大），設 $(u, w) \in M$。令 $M'' = M - \{(u,w)\} + \{(u,v)\}$，$v$ 原本沒被匹配，$M''$ 仍是匹配且大小不變。
- $v$ 是葉子，唯一的邊就是 $(u, v)$，所以 $v$ 被匹配時一定是用 $(u, v)$。

因此一定存在包含 $(u, v)$ 的最大匹配。

**(3)** 反覆「拿一片葉子和它的 parent 配對，再把兩者刪掉」：

```text
以任一點為根做 DFS,得到後序(post-order)
matched[·] ← false
依後序處理每個非根節點 v,其 parent 為 p:
    if not matched[v] and not matched[p]
        把 (v, p) 加入 M
        matched[v] ← matched[p] ← true
```

依後序處理時，輪到 $v$ 時它的子孫都已處理完，若 $v$ 還沒被配對，它在剩下的樹中就相當於葉子，套用 (2) 的觀察把它和 parent 配對。

達到線性時間的機制：用 **adjacency list** 存樹、用一次 **DFS 產生後序**（或用 queue 維護目前 degree 為 1 的頂點），每個頂點與邊只處理常數次，總共 $O(n)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 24, 'essay', 'We are given a set of $C$ classes and $R$ classrooms and we would like to assign as many classes to classrooms as possible. Due to equipment constraint not every class can be assigned to every classroom. Instead we will be given a set $M$ of pairs $(c, r)$, and each pair indicates that class $c$ can be assigned to classroom $r$. In addition, a class, if assigned, will be assigned to a *unique* classroom. Therefore it is possible that we cannot assign every class to a unique classroom. Our goal is to assign as many classes to classrooms as possible.

We consider the following example. Let a lower case letter indicate a class and a positive integer indicate the index of a classroom. Let $M = \{(a, 1), (a, 2), (b, 2)\}$, which means class $a$ can be assigned to classroom 1 and 2, but class $b$ can only be assigned to classroom 2. Now given the set $M$, please find the *maximum* number of classes that can be assigned to classrooms. In the previous example the answer is 2 since we can assign class $a$ to classroom 1 and $b$ to classroom 2.

We can use Ford-Fulkerson method to solve this problem. Basically the Ford-Fulkerson method initialized the flow to 0, then repeatedly find an augmenting path $p$, and adjusts the capacity along the path found on the residual network, until no augmenting path can be found.

(a) Now assume that Ford-Fulkerson method can find the maximum flow in a network, how do we convert our problem into a network flow problem so that we can use Ford-Fulkerson method to solve it?

(b) Prove that Ford-Fulkerson method can correctly solve our problem by your conversion. To be more specific, is it true that *any* maximum flow will give you a correct answer for the classroom problem? Also is it true that the answer from the Ford-Fulkerson method will give you a correct answer in our classroom problem?', '**(a)** 這是 bipartite matching。建流網路：

- 新增 source $s$ 和 sink $t$；
- 對每個課程 $c$：邊 $s \to c$，容量 1；
- 對每個教室 $r$：邊 $r \to t$，容量 1；
- 對每個 $(c, r) \in M$：邊 $c \to r$，容量 1。

最大流的值就是最多能排的課程數；流量為 1 的 $c \to r$ 邊就是排課結果。

**(b)**

**整數流與排課一一對應**：若流 $f$ 每條邊都是 0 或 1，$s \to c$ 容量 1，所以每個課程最多流出 1 單位，最多用到一條 $c \to r$；$r \to t$ 容量 1，所以每間教室最多收到 1 單位。流量為 1 的 $c \to r$ 邊就構成合法的排課，數量等於 $|f|$。反過來，任何排課都能對應到一個同樣大小的整數流。所以「最大整數流的值 = 最多能排的課程數」。

**任意最大流都對嗎？** 不一定。最大流的**值**一定等於答案，但最大流本身可能不是整數流（例如某個課程把 0.5、0.5 分給兩間教室），這樣就讀不出排課結果。

**Ford-Fulkerson 的結果對嗎？** 對。所有容量都是整數時，Ford-Fulkerson 從 0 開始，每次沿 augmenting path 增加的量是剩餘容量的最小值，也是整數，所以全程都是整數流（integrality theorem）。它結束時得到的是最大流而且是整數流，由上面的對應就是一組最佳排課。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 25, 'essay', 'The following graph is a maximum flow problem. Each edge is labeled with its capacity. What is the maximum flow from vertex $s$ to vertex $t$.

```graph
node s 0 1.5
node v_1 2 0
node v_2 2 3
node v_3 5 0
node v_4 5 3
node t 7 1.5
s -> v_1 16
s -> v_2 13
v_2 -> v_1 4
v_1 -> v_3 12
v_3 -> v_2 9 @0.35
v_2 -> v_4 14
v_4 -> v_3 7
v_3 -> t 20
v_4 -> t 4
```', '最大流為 **23**。

用 Edmonds-Karp 找 augmenting path：

| 路徑 | 增加 |
|---|---|
| $s \to v_1 \to v_3 \to t$ | 12 |
| $s \to v_2 \to v_4 \to t$ | 4 |
| $s \to v_2 \to v_4 \to v_3 \to t$ | 7 |

合計 $12 + 4 + 7 = 23$。

驗證：割 $S = \{s, v_1, v_2, v_4\}$、$T = \{v_3, t\}$，跨過去的邊 $v_1 \to v_3$ (12)、$v_4 \to v_3$ (7)、$v_4 \to t$ (4)，容量 $12 + 7 + 4 = 23$，等於流量，所以 23 就是最大流。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 26, 'essay', '(a) What is the maximum $s - t$ flow in the graph below?

```graph
node s 0 0
node a 2.7 0
node t 5.4 0
node b 1.4 2.2
node c 4 2.2
s -> a 3
s -> b 6
a -> b 2
a -> t 7
b -> c 6
c -> a 1
c -> t 3
```

(b) Draw a line that slices the graph into two pieces along the minimum $s - t$ cut.

(c) Draw the residual graph that results after running the Ford-Fulkerson algorithm to completion on the above graph. Label the edges with their residual capacities.', '**(a)** 最大流為 **7**。

| 路徑 | 增加 |
|---|---|
| $s \to a \to t$ | 3 |
| $s \to b \to c \to t$ | 3 |
| $s \to b \to c \to a \to t$ | 1 |

**(b)** 最小割 $S = \{s, b, c\}$、$T = \{a, t\}$，切到的邊是 $s \to a$ (3)、$c \to a$ (1)、$c \to t$ (3)，容量 $3 + 1 + 3 = 7$。（$a \to b$ 是從 $T$ 指回 $S$，不算。）

**(c)** 最後的流量：$s \to a$ 3、$s \to b$ 4、$b \to c$ 4、$c \to a$ 1、$c \to t$ 3、$a \to t$ 4、$a \to b$ 0。residual graph（每條邊標剩餘容量，0 的邊省略）：

```graph
caption Residual graph
node s 0 0
node a 2.7 0
node t 5.4 0
node b 1.4 2.2
node c 4 2.2
a -> s 3
s -> b 2
b -> s 4
a -> b 2
a -> t 3
t -> a 4
b -> c 2
c -> b 4
a -> c 1
t -> c 3
```

從 $s$ 只能走到 $b$、$c$，到不了 $t$，確認已是最大流；能走到的 $\{s, b, c\}$ 就是 (b) 的最小割。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 27, 'truefalse', 'If all edges in the graph have integer capacities, then there exists a maximum flow in which all flows are integers.', '對（integrality theorem）。容量都是整數時，Ford-Fulkerson 每次沿 augmenting path 增加的量是路徑上剩餘容量的最小值，也是整數；從流量 0 開始，全程保持整數流，結束時就得到一個整數的最大流。

（注意是「存在」整數最大流，不代表每個最大流都是整數。）', 'T');
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (9, 7, 28, 'Consider the following graph. Please answer the following questions.

```graph
node A 2 0
node B 5 0.3
node F 0 2
node G 3 2
node C 6.5 2.2
node E 2 4
node D 5 4
A -- B 1
A -- G 2
A -- F 8
B -- C 7
G -- C 5
G -- E 3
F -- E 9
E -- D 4
C -- D 6
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 28, 'choice', 'What is the cost of the minimum cost spanning tree of the graph?

(a) 27
(b) 21
(c) 25
(d) 20
(e) None of the above', '答案是 (e)，最小成本是 **23**。

Kruskal：依權重加入 $AB$ 1、$AG$ 2、$GE$ 3、$ED$ 4、$GC$ 5；$CD$ 6、$BC$ 7 會形成 cycle，跳過；$AF$ 8 加入。共 6 條邊，

$$1 + 2 + 3 + 4 + 5 + 8 = 23$$', 'E', 9, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 28, 'choice', 'When Kruskal''s algorithm is used, what is the weight of the last edge to be added into the minimum cost spanning tree of the above graph?

(a) 6
(b) 7
(c) 8
(d) 9
(e) None of the above', '答案是 (c) 8。

依序考慮：1 ($AB$) ✓、2 ($AG$) ✓、3 ($GE$) ✓、4 ($ED$) ✓、5 ($GC$) ✓、6 ($CD$) ✗（$C$、$D$ 已經經由 $G$–$E$ 連通）、7 ($BC$) ✗、8 ($AF$) ✓。最後加入的是 $AF$，權重 8。', 'C', 9, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 28, 'choice', 'When Prim''s algorithm is used and starts from node $F$, what is the weight of the last edge to be added into the minimum cost spanning tree of the above graph?

(a) 5
(b) 6
(c) 7
(d) 8
(e) None of the above', '答案是 (a) 5。

Prim 從 $F$ 開始，每次加入連到樹外最輕的邊：

| 步驟 | 候選中最輕的邊 | 加入 |
|---|---|---|
| 1 | $FA$ 8、$FE$ 9 | $FA$ 8 |
| 2 | $AB$ 1、$AG$ 2 | $AB$ 1 |
| 3 | $AG$ 2、$BC$ 7 | $AG$ 2 |
| 4 | $GE$ 3、$GC$ 5 | $GE$ 3 |
| 5 | $ED$ 4、$GC$ 5 | $ED$ 4 |
| 6 | $GC$ 5、$DC$ 6 | $GC$ 5 |

最後加入的邊權重是 5。', 'A', 9, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 29, 'essay', 'Given a weighted, undirected graph $G$: Let $(u, v)$ be a minimum-weight edge in a graph $G$. Please show that $(u, v)$ must belong to some minimum spanning tree of $G$.', '設 $T$ 是 $G$ 的一棵 MST。若 $(u, v) \in T$，得證。

否則把 $(u, v)$ 加進 $T$，會形成一個 cycle。這個 cycle 上除了 $(u, v)$ 之外還有別的邊，取其中一條 $(x, y)$。令

$$T'' = T \cup \{(u,v)\} - \{(x,y)\}$$

$T''$ 仍然連通、有 $|V| - 1$ 條邊，是一棵 spanning tree。因為 $(u, v)$ 是全圖最輕的邊，$w(u,v) \le w(x,y)$，所以

$$w(T'') = w(T) + w(u,v) - w(x,y) \le w(T)$$

$T$ 是最小的，所以 $w(T'') = w(T)$，$T''$ 也是 MST，而且包含 $(u, v)$。

（也可以用 cut property：對任何把 $u$、$v$ 分開的 cut，$(u, v)$ 都是跨過這個 cut 的最輕邊，所以是 light edge。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 30, 'essay', 'Let $G = (V, E)$ be a connected, undirected graph with edge-weight function $w : E \to R$, and assume that all the edge weights are distinct. Consider a cycle $(v_1, v_2, \ldots, v_k, v_{k+1})$ in $G$, where $v_{k+1} = v_1$, and let $(v_i, v_{i+1})$ be the edge in the cycle with the largest edge weight. Prove that $(v_i, v_{i+1})$ does not belong to the minimum spanning tree $T$ of $G$.', '反證法。假設 $e = (v_i, v_{i+1}) \in T$。

把 $e$ 從 $T$ 刪掉，$T$ 分成兩個部分，$v_i$ 和 $v_{i+1}$ 各在一邊，形成一個 cut $(S, V - S)$。

cycle 上除了 $e$ 之外的部分，是一條從 $v_{i+1}$ 繞回 $v_i$ 的路徑，起點和終點在 cut 的兩側，所以這條路徑上至少有一條邊 $e''$ 跨過這個 cut。$e'' \ne e$，又因為 $e$ 是 cycle 上最重的邊、權重互不相同，

$$w(e'') < w(e)$$

令 $T'' = T - \{e\} \cup \{e''\}$，$e''$ 重新把兩個部分連起來，$T''$ 是 spanning tree，且 $w(T'') = w(T) - w(e) + w(e'') < w(T)$，和 $T$ 是 MST 矛盾。所以 $e \notin T$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 31, 'choice', 'The following statements $S_A$ and $S_B$ about minimum spanning tree (MST) may not be correct. Assume that the weighted graph $G = (V, E)$ is undirected and connected. Do not assume that edge weights are distinct unless this is specifically stated. Consider the following two statements:

$S_A$: If the lightest edge in $G$ is unique, then it must be part of every MST of $G$.

$S_B$: If $G$ has a cycle with a unique lightest edge $e$, then $e$ must be part of every MST of $G$.

(a) Both $S_A$ and $S_B$ are false.
(b) Both $S_A$ and $S_B$ are true.
(c) $S_A$ is true and $S_B$ is false.
(d) $S_A$ is false and $S_B$ is true.', '答案是 (c)。

**$S_A$ 對**：設 $e = (u, v)$ 是唯一最輕的邊，若某棵 MST $T$ 不含 $e$，把 $e$ 加入形成 cycle，cycle 上其他邊都比 $e$ 重，拿掉其中一條會得到更輕的 spanning tree，矛盾。

**$S_B$ 錯**：一條邊是某個 cycle 上最輕的，不代表它在整個圖中夠輕。反例：

- cycle $a$–$b$–$c$：$ab$ = 3、$bc$ = 4、$ca$ = 5，$ab$ 是這個 cycle 上唯一最輕的邊；
- 另外加一個頂點 $d$：$ad$ = 1、$db$ = 1。

MST 是 $\{ad, db, bc\}$（總重 6），不包含 $ab$。（cycle 上**最重**的邊才有對應的性質：唯一最重的邊一定不在任何 MST 中。）', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 32, 'essay', 'Given a connected, undirected graph $G = (V, E)$ with a weight function $w : E \to \mathbf{R}^+$, a *bottleneck spanning tree* $T$ of $G$ is defined to be a spanning tree of $G$ whose largest edge weight is minimum over all spanning trees of $G$. Moreover, the weight of the maximum-weight edge of $T$ is called the value of the bottleneck spanning tree.

(a) Either prove that the following statement is true or give a counterexample to show that it is false: Any bottleneck spanning tree is also a minimum spanning tree.

(b) Either prove that the following statement is true or give a counterexample to show that it is false: Any minimum spanning tree is also a bottleneck spanning tree.

(c) Give an $O(|V| + |E|)$ time algorithm to solve the following problem: Given a graph $G$ and a positive integer $k$, determine whether the value of the bottleneck spanning tree is at most $k$.', '**(a) 錯。** 反例：三角形 $a, b, c$，$ab$ = 1、$bc$ = 1、$ca$ = 2，另外 $c$–$d$ = 5。任何 spanning tree 都必須包含 $cd$（5），所以 bottleneck value 是 5，$\{ca, cb, cd\}$（總重 8）是 bottleneck spanning tree，但 MST 是 $\{ab, bc, cd\}$（總重 7）。

**(b) 對。** 設 $T$ 是 MST，最重的邊 $e = (u, v)$，假設存在 bottleneck spanning tree $T''$ 的所有邊都比 $w(e)$ 輕。從 $T$ 刪掉 $e$ 得到 cut $(S, V-S)$，$T''$ 連通，所以有一條邊 $e''$ 跨過這個 cut，且 $w(e'') < w(e)$。$T - \{e\} \cup \{e''\}$ 是更輕的 spanning tree，和 $T$ 是 MST 矛盾。所以 MST 的最大邊權重就是最小可能值，MST 是 bottleneck spanning tree。

**(c)**

1. 只保留權重 $\le k$ 的邊，得到子圖 $G_k$。$O(V + E)$。
2. 對 $G_k$ 做一次 BFS 或 DFS，檢查是否連通。$O(V + E)$。
3. 連通就回答「是」（$G_k$ 的任一棵 spanning tree 最大邊都 $\le k$），否則「否」。

總時間 $O(V + E)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 33, 'essay', 'Consider the following undirected graph $G = (V, E)$.

```graph
node n_1 2.5 0
node n_2 0 2.2
node n_3 2.5 2.2
node n_4 5 2.2
node n_5 1.2 4.2
node n_6 3.8 4.2
n_1 -- n_2 30
n_1 -- n_4 25
n_2 -- n_3 5
n_2 -- n_5 20
n_3 -- n_4 50
n_3 -- n_5 35
n_3 -- n_6 15
n_4 -- n_6 40
n_5 -- n_6 10
```

Draw the process of finding a minimum spanning tree using Kruskal''s algorithm.', '邊依權重排序後逐一考慮，兩端已連通就跳過：

| 步驟 | 邊 | 權重 | 結果 | 連通的部分 |
|---|---|---|---|---|
| 1 | $n_2 n_3$ | 5 | 加入 | $\{n_2, n_3\}$ |
| 2 | $n_5 n_6$ | 10 | 加入 | $\{n_2, n_3\}$、$\{n_5, n_6\}$ |
| 3 | $n_3 n_6$ | 15 | 加入 | $\{n_2, n_3, n_5, n_6\}$ |
| 4 | $n_2 n_5$ | 20 | 跳過（形成 cycle） | |
| 5 | $n_1 n_4$ | 25 | 加入 | $\{n_1, n_4\}$ |
| 6 | $n_1 n_2$ | 30 | 加入 | 全部連通 |

6 個頂點已有 5 條邊，結束。MST 總權重 $5 + 10 + 15 + 25 + 30 = 85$。

```graph
caption MST（粗線）
node n_1 2.5 0
node n_2 0 2.2
node n_3 2.5 2.2
node n_4 5 2.2
node n_5 1.2 4.2
node n_6 3.8 4.2
n_1 -- n_2 30 bold
n_1 -- n_4 25 bold
n_2 -- n_3 5 bold
n_2 -- n_5 20
n_3 -- n_4 50
n_3 -- n_5 35
n_3 -- n_6 15 bold
n_4 -- n_6 40
n_5 -- n_6 10 bold
```', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 34, 'essay', 'Use Kruskal''s algorithm to find the minimum spanning tree of the following graph.

```graph
node A 2 0
node E 0 1.8
node B 4 1.8
node D 0.9 3.7
node C 3.1 3.7
A -- E 1
A -- D 2
A -- C 6
A -- B 7
E -- D 3
B -- C 4
D -- C 5
```', '| 邊 | 權重 | 結果 |
|---|---|---|
| $AE$ | 1 | 加入 |
| $AD$ | 2 | 加入 |
| $ED$ | 3 | 跳過（$E$、$D$ 已經經由 $A$ 連通） |
| $BC$ | 4 | 加入 |
| $DC$ | 5 | 加入，全部連通 |

MST 為 $\{AE, AD, BC, DC\}$，總權重 $1 + 2 + 4 + 5 = 12$。

```graph
node A 2 0
node E 0 1.8
node B 4 1.8
node D 0.9 3.7
node C 3.1 3.7
A -- E 1 bold
A -- D 2 bold
A -- C 6
A -- B 7
E -- D 3
B -- C 4 bold
D -- C 5 bold
```', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 35, 'essay', 'Please use Kruskal''s algorithm to find the minimum spanning tree for the following graph. Provide the edges in the order in which they would be found by Kruskal''s algorithm.

```graph
node A 0 1
node B 2 1
node C 4 1
node D 6 1
node E 8 1
node F 0 2.6
node G 2 2.6
node H 4 2.6
node I 6 2.6
node J 8 2.6
A -- B 15
A -- G 2
A -- F 30
B -- C 4
B -- G 10
C -- G 7
C -- D 10
C -- H 13
C -- E 9 bend=-0.3
D -- E 6
D -- H 6
D -- I 15
D -- J 2
E -- J 9
F -- G 20
F -- H 13 bend=0.3
G -- H 8
H -- I 8
I -- J 1
```', '依序找到的邊（同權重時順序可以互換）：

| 順序 | 邊 | 權重 |
|---|---|---|
| 1 | $IJ$ | 1 |
| 2 | $AG$ | 2 |
| 3 | $DJ$ | 2 |
| 4 | $BC$ | 4 |
| 5 | $DE$ | 6 |
| 6 | $DH$ | 6 |
| 7 | $CG$ | 7 |
| 8 | $GH$ | 8 |
| 9 | $FH$ | 13 |

中間跳過的邊：$HI$ 8、$CE$ 9、$EJ$ 9、$BG$ 10、$CD$ 10、$CH$ 13（兩端都已連通）。10 個頂點共 9 條邊，總權重 $1+2+2+4+6+6+7+8+13 = 49$。

```graph
node A 0 1
node B 2 1
node C 4 1
node D 6 1
node E 8 1
node F 0 2.6
node G 2 2.6
node H 4 2.6
node I 6 2.6
node J 8 2.6
A -- B 15
A -- G 2 bold
A -- F 30
B -- C 4 bold
B -- G 10
C -- G 7 bold
C -- D 10
C -- H 13
C -- E 9 bend=-0.3
D -- E 6 bold
D -- H 6 bold
D -- I 15
D -- J 2 bold
E -- J 9
F -- G 20
F -- H 13 bend=0.3 bold
G -- H 8 bold
H -- I 8
I -- J 1 bold
```', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 36, 'essay', 'What is the summed edge weight if you transform the following graph to a minimum spanning tree?

```graph
node A 1 0.3
node C 2.4 0.5
node D 4.5 0
node E 6 1.2
node B 0 1.7
node G 3 2
node H 4.8 2.6
node F 1.3 2.8
A -- B 6
A -- C 9
A -- F 3
A -- G 6
B -- F 2
C -- G 1
C -- D 7
D -- G 5
D -- E 3
D -- H 4
E -- H 4
F -- G 1
G -- H 9
```', '總權重為 **19**。

Kruskal：$CG$ 1、$FG$ 1、$BF$ 2、$AF$ 3、$DE$ 3、$DH$ 4 加入；$EH$ 4 形成 cycle 跳過；$DG$ 5 加入，把 $\{D, E, H\}$ 和其他頂點連起來。8 個頂點、7 條邊：

$$1 + 1 + 2 + 3 + 3 + 4 + 5 = 19$$', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 37, 'essay', 'Design a polynomial-time algorithm to compute the maximum spanning tree, i.e., the spanning tree that has the largest total edge weight.', '**把 Kruskal 的排序方向反過來**：邊依權重**由大到小**排序，依序加入不會形成 cycle 的邊。

```text
MAX-SPANNING-TREE(G)
    T ← ∅
    for each v ∈ V: MAKE-SET(v)
    依 w 由大到小排序 E
    for each (u, v) in this order
        if FIND-SET(u) ≠ FIND-SET(v)
            T ← T ∪ {(u, v)}
            UNION(u, v)
    return T
```

等價的做法是把每條邊權重改成 $-w$，求 MST。MST 的正確性證明（cut property）只用到權重的大小比較，所以對 $-w$ 一樣成立；$-w$ 的最小生成樹就是 $w$ 的最大生成樹。

時間和 Kruskal 一樣，$O(E \log V)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 38, 'essay', 'A graph $G$ has edges which are colored either red or blue. Give the fastest algorithm that you can think of to compute a spanning tree with as few blue edges as possible.', '把紅邊的權重設為 0、藍邊設為 1，求 MST 即可，MST 的總權重就是藍邊數量。權重只有兩種，可以不必排序，做到線性時間：

1. 只用**紅邊**做 BFS／DFS，找出紅邊構成的 connected components，並在每個 component 中取一棵 spanning tree。$O(V + E)$。
2. 把每個紅色 component 縮成一個點，再用**藍邊**連接這些點：對縮點後的圖做 BFS／DFS 取 spanning tree。$O(V + E)$。

相當於 Kruskal 先處理所有權重 0 的邊、再處理權重 1 的邊（同權重內順序任意），所以得到的是 MST，藍邊最少。總時間 $O(V + E)$（若用 union-find 實作則是 $O(E\,\alpha(V))$）。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 39, 'essay', 'Consider the following undirected graph $G = (V, E)$.

```graph
node n_1 2.5 0
node n_2 0 2.2
node n_3 2.5 2.2
node n_4 5 2.2
node n_5 1.2 4.2
node n_6 3.8 4.2
n_1 -- n_2 30
n_1 -- n_4 25
n_2 -- n_3 5
n_2 -- n_5 20
n_3 -- n_4 50
n_3 -- n_5 35
n_3 -- n_6 15
n_4 -- n_6 40
n_5 -- n_6 10
```

Draw the process of solving the single-source shortest path problem with node $n_1$ as the source vertex using Dijkstra''s algorithm.', '每一輪取出目前距離最小的頂點，更新它的鄰居（— 表示已確定）：

| 取出 | $n_1$ | $n_2$ | $n_3$ | $n_4$ | $n_5$ | $n_6$ |
|---|---|---|---|---|---|---|
| 初始 | 0 | ∞ | ∞ | ∞ | ∞ | ∞ |
| $n_1$ (0) | — | 30 | ∞ | 25 | ∞ | ∞ |
| $n_4$ (25) | — | 30 | 75 | — | ∞ | 65 |
| $n_2$ (30) | — | — | 35 | — | 50 | 65 |
| $n_3$ (35) | — | — | — | — | 50 | 50 |
| $n_5$ (50) | — | — | — | — | — | 50 |
| $n_6$ (50) | — | — | — | — | — | — |

最短距離：$n_1$ 0、$n_2$ 30、$n_3$ 35、$n_4$ 25、$n_5$ 50、$n_6$ 50。

最短路徑樹：$n_1 \to n_2$、$n_1 \to n_4$、$n_2 \to n_3$、$n_2 \to n_5$、$n_3 \to n_6$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 40, 'essay', 'Does the Dijkstra''s algorithm allow the edges having negative weight in the input? Please give the reasons to support your conclusion.', '**不允許。**

Dijkstra 每次取出距離最小的頂點 $u$ 後，就認定 $d[u]$ 是最終的最短距離，之後不再更新。這個推論依賴「所有邊權重非負」：任何其他還沒確定的頂點距離都 $\ge d[u]$，再經過非負的邊也不可能變得比 $d[u]$ 小。

有負邊時這個推論就不成立。反例：$s \to a$ = 2、$s \to b$ = 3、$b \to a$ = −2。Dijkstra 先取出 $a$，認定 $d[a] = 2$；但實際最短路徑是 $s \to b \to a$，長度 1。

有負邊（但沒有負 cycle）時應改用 Bellman-Ford，或在 DAG 上依 topological order 做 relaxation。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 41, 'essay', 'We are given a directed graph $G = (V, E)$ on which each edge $(u, v) \in E$ has an associated value $r(u, v)$, which is a real number in the range $0 \le r(u, v) \le 1$ that represents the reliability of a communication channel from vertex $u$ to vertex $v$. We interpret $r(u, v)$ as the probability that the channel from $u$ to $v$ will not fail, and we assume that these probabilities are independent. Give an efficient algorithm to find the most reliable path between two given vertices.', '一條路徑的可靠度是各邊機率的**乘積**，要找乘積最大的路徑。

**做法一：取對數變成最短路徑。** 令 $w(u,v) = -\log r(u,v) \ge 0$（$r = 0$ 的邊直接刪掉）。

$$\max \prod r(u,v) \iff \max \sum \log r(u,v) \iff \min \sum \left(-\log r(u,v)\right)$$

權重都非負，用 Dijkstra 求最短路徑即可。

**做法二：直接修改 Dijkstra。** $d[s] = 1$、其他為 0，每次取出 $d$ **最大**的頂點，relaxation 改成

$$\text{if } d[v] < d[u] \cdot r(u,v): \quad d[v] \gets d[u] \cdot r(u,v)$$

因為 $r \le 1$，路徑越長乘積只會越小，和 Dijkstra 中「邊權重非負」的條件對應，所以正確。

用 Fibonacci heap 時間 $O(E + V \log V)$，binary heap 為 $O(E \log V)$。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (10, 7, 42, 'Given an undirected graph $G = (V, E)$ with $n = |V|$, $m = |E|$ and weights $w : E \to R^+$, we define an order $v_1, \ldots, v_n$ of $V$ a Magic Order if for all $i \in \{2, \ldots, n\}$:

$$\sum_{e \in E(\{v_1, \ldots, v_{i-1}\}, \{v_i\})} w(e) = \max_{j \in \{i, \ldots, n\}} \sum_{e \in E(\{v_1, \ldots, v_{i-1}\}, \{v_j\})} w(e),$$

where $E(A, B)$ indicates the edges between disjoint vertex subsets $A$ and $B$. Consider the following incomplete algorithm.

**Algorithm 4:** Magic_Order(G)

```text
1  set key(v) = 0 for all v ∈ V;
2  for i = 1 to n do
3      choose v_i from V \ {v_1, …, v_{i-1}} such that it has maximum key value
         (breaking ties arbitrarily)
4      for v ∈ V \ {v_1, …, v_i} do
5          key(v) = key(v) + _____
6      end
7  end
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 42, 'choice', 'What is the missing part in line 5 in the above Algorithm?

(a) $\sum_{e \in E(\{v_1, \ldots, v_{i-1}\}, \{v\})} w(e)$
(b) $\sum_{e \in E(\{v_1, \ldots, v_{i-1}\}, \{v_j\})} w(e)$
(c) $\sum_{e \in E(\{v_{i-1}\}, \{v\})} w(e)$
(d) $\sum_{e \in E(\{v_{i-1}\}, \{v_i\})} w(e)$
(e) $\sum_{e \in E(\{v_i\}, \{v\})} w(e)$', '答案是 (e)。

$\text{key}(v)$ 要維持「$v$ 和已選頂點 $\{v_1, \ldots, v_i\}$ 之間的邊權重總和」。每選出一個新的 $v_i$，只要把 $v$ 和 $v_i$ 之間的邊權重加上去。這就是 Stoer-Wagner 最小割演算法中的 maximum adjacency ordering，結構和 Prim 很像，只是 key 用加總而不是取最小值。', 'E', 10, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 42, 'choice', 'Which of the following statements are (or is) true?

(a) It takes $O(n)$ time for line 3, if it is implemented with an array.
(b) If use a binary heap, then the cost of line 3 is $O(\sqrt{\log n})$.
(c) If use a Fibonacci heap, then the amortized cost of line 3 is $O(\log n)$.
(d) If use a Fibonacci heap, then line 5 has the amortized cost $O(1)$.
(e) If use a binary heap, then line 5 has worst case time complexity $O(\log n)$.', '答案是 (a)(c)(d)(e)。

- (a) 對：用陣列存 key，找最大值要掃過一遍，$O(n)$。
- (b) 錯：binary heap 的 extract-max 是 $O(\log n)$。
- (c) 對：Fibonacci heap 的 extract-max 攤銷 $O(\log n)$。
- (d) 對：key 只會變大，用 max-heap 是 increase-key（對應 min-heap 的 decrease-key），Fibonacci heap 攤銷 $O(1)$。
- (e) 對：binary heap 調整 key 後往上 sift，最壞 $O(\log n)$。', 'ACDE', 10, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 42, 'choice', 'With Fibonacci Heap, the above algorithm has amortized cost \_\_\_\_\_. (pick one as close as possible)

(a) $O(n \log n)$
(b) $O(m \log n)$
(c) $O(n + m \log n)$
(d) $O(m + n \log n)$
(e) $O(m \log m)$', '答案是 (d) $O(m + n\log n)$。

line 3 執行 $n$ 次 extract-max，每次 $O(\log n)$，共 $O(n \log n)$。line 5 實際上只需要對 $v_i$ 的鄰居更新，所有迴圈合計 $O(m)$ 次 increase-key，每次攤銷 $O(1)$，共 $O(m)$。總共 $O(m + n \log n)$，和用 Fibonacci heap 實作的 Prim 一樣。', 'D', 10, 3);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (11, 7, 43, 'Given a weighted undirected graph $G = (V, E)$, let $\delta[u, v]$ denote the distance (the length of a shortest path) from vertex $u$ to vertex $v$. A path $[v_1, v_2, \ldots, v_k]$ is said to be a *progress path*, if $\delta[v_i, v_k] > \delta[v_{i+1}, v_k]$ for $1 \le i < k$. For example, consider the graph with vertex set $\{1, 2, 3, 4\}$ and edge set: (1, 2, 2), (2, 4, 1), (3, 1, 2), (3, 4, 2), (1, 4, 3), where each triple $(i, j, t)$ represents there is an undirected edge between $i$ and $j$ with weight $t$. Then, in this graph, there are totally 2 shortest paths from 1 to 4 (i.e., [1, 2, 4] and [1, 4]) and there are 3 progress paths from 1 to 4 (they are [1, 2, 4], [1, 4] and [1, 3, 4]).

Now consider another graph with vertex set $\{a, b, c, d, e, f, g, h\}$ and edge set: $(a, b, 3)$, $(a, c, 1)$, $(b, c, 1)$, $(b, e, 5)$, $(b, f, 4)$, $(c, d, 9)$, $(d, e, 5)$, $(d, g, 3)$, $(e, f, 2)$, $(e, g, 2)$, $(f, h, 7)$, $(g, h, 4)$.

```graph
node a 0 1
node b 1.6 0
node c 1.6 2
node d 3.6 2.4
node e 3.6 0.8
node f 3.6 -0.6
node g 5 1.6
node h 6.4 0.4
a -- b 3
a -- c 1
b -- c 1
b -- e 5
b -- f 4
c -- d 9
d -- e 5
d -- g 3
e -- f 2
e -- g 2
f -- h 7
g -- h 4
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 43, 'choice', 'According to this graph, choose the correct item(s):

(a) $\delta[a, h] = 13$
(b) $\delta[b, h] = 12$
(c) $\delta[d, h] = 6$
(d) $\delta[e, h] = 5$
(e) $\delta[f, h] = 7$', '答案是 (a)(e)。

從 $h$ 做 Dijkstra（無向圖，$\delta[v, h] = \delta[h, v]$）：

| 頂點 | $h$ | $g$ | $e$ | $d$ | $f$ | $b$ | $c$ | $a$ |
|---|---|---|---|---|---|---|---|---|
| $\delta[\cdot, h]$ | 0 | 4 | 6 | 7 | 7 | 11 | 12 | 13 |

- (a) 對：$a \to b \to e \to g \to h$，$3 + 5 + 2 + 4 = 13$（或 $a \to b \to f \to h$ $= 3 + 4 + 7 = 14$ 較長）。
- (b) 錯：$\delta[b, h] = 11$（$b \to f \to h$ 或 $b \to e \to g \to h$）。
- (c) 錯：$\delta[d, h] = 7$（$d \to g \to h$）。
- (d) 錯：$\delta[e, h] = 6$（$e \to g \to h$）。
- (e) 對：$\delta[f, h] = 7$（直接 $f \to h$；$f \to e \to g \to h$ 為 8）。', 'AE', 11, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 43, 'choice', 'Following the previous question, choose the correct item(s):

(a) $[b, c, d, g, h]$ is a progress path.
(b) $[b, e, d, g, h]$ is a progress path.
(c) $[b, e, f, h]$ is a progress path.
(d) $[a, b, f, h]$ is a progress path.
(e) $[a, b, e, g, h]$ is a progress path.', '答案是 (d)(e)。

progress path 上每一步到 $h$ 的距離都要嚴格變小。用上一小題的距離檢查：

- (a) $b$ 11 → $c$ 12：變大，不是。
- (b) $b$ 11 → $e$ 6 → $d$ 7：變大，不是。
- (c) $b$ 11 → $e$ 6 → $f$ 7：變大，不是。
- (d) $a$ 13 → $b$ 11 → $f$ 7 → $h$ 0：是。
- (e) $a$ 13 → $b$ 11 → $e$ 6 → $g$ 4 → $h$ 0：是。', 'DE', 11, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 43, 'choice', 'Following the previous question, choose the correct item(s):

(a) There is totally 1 progress path from $e$ to $h$.
(b) There are totally 9 progress path from $a$ to $h$.
(c) There is totally 1 progress path from $f$ to $h$.
(d) There are totally 3 progress path from $b$ to $h$.
(e) There are totally 5 progress path from $c$ to $h$.', '答案是 (a)(d)(e)。

令 $P(v)$ 為 $v$ 到 $h$ 的 progress path 數。下一步只能走到距離更小的鄰居：

$$P(h) = 1, \qquad P(v) = \sum_{u \in \text{Adj}(v),\ \delta[u,h] < \delta[v,h]} P(u)$$

依距離由小到大計算：

| 頂點 | 可走的鄰居 | $P$ |
|---|---|---|
| $g$ (4) | $h$ | 1 |
| $e$ (6) | $g$ | 1 |
| $d$ (7) | $e$、$g$ | 2 |
| $f$ (7) | $e$、$h$ | 2 |
| $b$ (11) | $e$、$f$ | 3 |
| $c$ (12) | $b$、$d$ | 5 |
| $a$ (13) | $b$、$c$ | 8 |

所以 (a) 1 對、(b) 應為 8、(c) 應為 2、(d) 3 對、(e) 5 對。', 'ADE', 11, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 44, 'choice', 'Consider the given directed graph. Let dist$(i, j)$ be the length of the shortest path from node $i$ to node $j$. What is dist$(A, C)$ + dist$(A, E)$ + dist$(A, F)$?

```graph
node A 0 2.4
node B 1.6 0.8
node D 1.6 4
node E 3.8 3.6
node C 5 0
node F 6.4 2
A -> B 5
A -> D 7
B -> C 5
C -> B 1
B -> D 8
B -> E -1 @0.35
D -> C 2 @0.35
D -> E -3
E -> A 3
E -> C 1
E -> F 5
C -> F 1
F -> C 2
```

(a) 10
(b) 12
(c) 13
(d) 15
(e) None of the above.', '答案是 (d) 15。

有負邊，用 Bellman-Ford（圖中沒有負 cycle）：

- $\text{dist}(A, B) = 5$
- $\text{dist}(A, D) = 7$
- $\text{dist}(A, E) = \min(5 - 1,\ 7 - 3) = 4$
- $\text{dist}(A, C) = \min(5 + 5,\ 7 + 2,\ 4 + 1) = 5$
- $\text{dist}(A, F) = \min(4 + 5,\ 5 + 1) = 6$

$$5 + 4 + 6 = 15$$', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 45, 'essay', 'Prove or disprove: The single-source shortest paths problem can be solved in linear time in directed acyclic graphs.', '**成立。** 演算法（DAG-SHORTEST-PATHS）：

```text
DAG-SHORTEST-PATHS(G, w, s)
    對 G 做 topological sort
    d[s] ← 0, 其他 d[v] ← ∞
    for each u in topological order
        for each v ∈ Adj[u]
            RELAX(u, v, w)        // if d[v] > d[u] + w(u,v) then 更新
```

**時間**：topological sort $O(V + E)$；每個頂點處理一次、每條邊 relax 一次，$O(V + E)$。總共是線性時間。

**正確性**：設 $s = v_0 \to v_1 \to \cdots \to v_k$ 是到 $v_k$ 的最短路徑。在 topological order 中 $v_0, v_1, \ldots, v_k$ 依序出現，所以邊 $(v_0,v_1), (v_1,v_2), \ldots$ 會依這個順序被 relax。由 path-relaxation property，最後 $d[v_k] = \delta(s, v_k)$。

這個方法允許負權重的邊（DAG 不可能有負 cycle）。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 46, 'choice', 'Consider the following activity network. What is the length of the critical path?

```graph
node A 0 2
node B 1.8 0.8
node C 1.8 2
node D 1.8 3.3
node E 3.4 0
node F 3.4 2
node G 3.4 2.9
node H 3.4 4.2
node I 5 0.8
node J 5 2
node K 5 3.4
node L 6.6 2
A -> B 4
A -> C 3
A -> D 6
B -> E 2
B -> J 5 @0.65
B -> G 3 @0.35
C -> F 5
D -> F 5
D -> H 2
E -> I 6
I -> L 2
J -> L 3
F -> K 3
G -> K 6
H -> K 3
K -> L 4
```

(a) 14
(b) 16
(c) 18
(d) 20
(e) none of the above', '答案是 (c) 18。

critical path 是 activity network（DAG）上從起點到終點的**最長路徑**。依 topological order 計算每個事件的最早發生時間 $e(v) = \max_{(u,v)}\left(e(u) + w(u,v)\right)$：

| 頂點 | A | B | C | D | E | F | G | H | I | J | K | L |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| $e(v)$ | 0 | 4 | 3 | 6 | 6 | 11 | 7 | 8 | 12 | 9 | 14 | 18 |

其中 $e(F) = \max(3 + 5,\ 6 + 5) = 11$、$e(K) = \max(11 + 3,\ 7 + 6,\ 8 + 3) = 14$、$e(L) = \max(12 + 2,\ 9 + 3,\ 14 + 4) = 18$。

critical path 為 $A \to D \to F \to K \to L$，長度 $6 + 5 + 3 + 4 = 18$。', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 47, 'essay', 'We are given a network of $C$ cities and $R$ roads. All roads are one-way, i.e., if a road goes from city $u$ to city $v$ then there will be no roads going from $v$ to $u$. In addition, the roads will not form any cycle. That is, you cannot start from a city $v$, go through several cities, and go back to $v$. Finally we assume that there is a capital that can go to all other cities in the network.

We want to compute the *minimum* number of days for a tourist to go from the capital to each non-capital city. When a tourist encounters a city $v$, he will spend $c(v) > 0$ days to visit all attractions in $v$. When a tourist goes from city $u$ to city $v$, he will spend $r(u, v) > 0$ days on the road. Now given the $c$ function values for all cities, and $r$ function values for all roads, please compute the *minimum* number of days for a tourist to go from the capital to each non-capital city. We use $M(v)$ to denote this minimum number of days from the capital to a city $v$.

We illustrate the problem with an example of four cities $A$, $B$, $C$, $D$ and four roads. Let $A$ be the capital and $c(A) = c(B) = c(C) = c(D) = 1$, and $r(A, B) = r(A, C) = r(B, D) = 2$, and $r(C, D) = 10$. Then $M(D) = c(A) + r(A, B) + c(B) + r(B, D) + c(D) = 7$. Similarly $M(B) = M(C) = 4$.

(a) Please derive an *optimal* algorithm to compute the $M$ function for all cities other than the capital.

(b) Please analyze the time complexity of your algorithm and prove that it is optimal.', '**(a)** 道路網是 DAG。把城市的停留天數併到進入它的邊上：邊 $(u, v)$ 的權重設為 $r(u, v) + c(v)$，問題就變成 DAG 上的單源最短路徑。

$$M(\text{capital}) = c(\text{capital}), \qquad M(v) = \min_{(u,v) \in E}\left(M(u) + r(u,v)\right) + c(v)$$

```text
對城市與道路做 topological sort
M[capital] ← c(capital), 其他 M[v] ← ∞
for each u in topological order
    for each road (u, v)
        M[v] ← min(M[v], M[u] + r(u, v) + c(v))
```

依 topological order 處理時，$u$ 的所有前驅都已處理完，$M(u)$ 已經是最終值。

以題目為例：$M(B) = 1 + 2 + 1 = 4$、$M(C) = 4$、$M(D) = \min(4 + 2,\ 4 + 10) + 1 = 7$。

**(b)** topological sort $O(C + R)$，每條道路 relax 一次 $O(R)$，總共 $O(C + R)$。

**最佳性**：任何正確的演算法都必須讀過每座城市的 $c(v)$ 和每條道路的 $r(u, v)$。若某條道路沒讀到，對手可以把它的天數改得非常小，讓某個城市的答案改變，演算法卻無法察覺。所以下界是 $\Omega(C + R)$，這個演算法達到下界，是最佳的。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 48, 'essay', 'Consider the problem of finding a vector $(x_1, x_2, x_3, x_4, x_5)$ satisfying the following constraints such that $x_1 + x_2 + x_3 + x_4 + x_5$ is maximized, where $x_i \le 0$ for $i = 1, \ldots, 5$. What are the maximum value and the corresponding vector?

$$
\begin{aligned}
x_1 - x_2 &\le 1 \\
x_1 - x_5 &\le -1 \\
x_2 - x_5 &\le 1 \\
x_3 - x_1 &\le 15 \\
x_4 - x_1 &\le 4 \\
x_4 - x_3 &\le -1 \\
x_5 - x_3 &\le -3 \\
x_5 - x_4 &\le 0
\end{aligned}
$$', '最大值為 **−10**，向量 $x = (-4, -2, 0, -1, -3)$。

這是 difference constraints。每個限制 $x_j - x_i \le b$ 對應一條邊 $v_i \to v_j$，權重 $b$；再加一個 source $v_0$，連到每個 $v_i$ 權重 0（對應 $x_i \le 0$）。用 Bellman-Ford 求 $\delta(v_0, v_i)$，$x_i = \delta(v_0, v_i)$ 就是一組可行解，而且每個 $x_i$ 都是所有可行解中最大的，所以總和也最大。

| 限制 | 邊 |
|---|---|
| $x_1 - x_2 \le 1$ | $v_2 \to v_1$ (1) |
| $x_1 - x_5 \le -1$ | $v_5 \to v_1$ (−1) |
| $x_2 - x_5 \le 1$ | $v_5 \to v_2$ (1) |
| $x_3 - x_1 \le 15$ | $v_1 \to v_3$ (15) |
| $x_4 - x_1 \le 4$ | $v_1 \to v_4$ (4) |
| $x_4 - x_3 \le -1$ | $v_3 \to v_4$ (−1) |
| $x_5 - x_3 \le -3$ | $v_3 \to v_5$ (−3) |
| $x_5 - x_4 \le 0$ | $v_4 \to v_5$ (0) |

最短距離：$x_3 = 0$；$x_4 = x_3 - 1 = -1$；$x_5 = x_3 - 3 = -3$；$x_1 = x_5 - 1 = -4$；$x_2 = x_5 + 1 = -2$。

驗算各限制都成立，總和 $-4 - 2 + 0 - 1 - 3 = -10$。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (12, 7, 49, 'Consider the problem of solving all-pairs shortest-paths on a weighted directed graph $G = (V, E)$. A famous dynamic programming algorithm gives a recursive formula to compute $d^{(k)}[i, j]$, the length of a shortest path from $i$ to $j$ using only vertices with indices not greater than $k$. Here it is assumed that the vertex set $V = \{1, 2, \ldots, n\}$ if the given graph contains $n$ vertices. Now if the given graph has 5 vertices and edges: (1, 4, −5), (1, 5, 2), (2, 1, 6), (3, 1, 1), (3, 2, 7), (4, 3, 4), (5, 2, −4), (5, 3, 3), (5, 4, 8), where each triple $(i, j, t)$ represents there is an edge directed from $i$ to $j$ with weight $t$. Then, after the execution of the algorithm, each term $d^{(k)}[i, j]$ will be computed correctly.

```graph
node 1 0 0
node 2 3 0
node 3 1.5 2.6
node 4 0 1.6
node 5 3 1.6
1 -> 4 -5
1 -> 5 2 @0.3
2 -> 1 6
3 -> 1 1 @0.35
3 -> 2 7 @0.35
4 -> 3 4
5 -> 2 -4
5 -> 3 3
5 -> 4 8
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 49, 'choice', 'For the following items, choose the correct one(s):

(a) $d^{(2)}[5, 1] = 2$
(b) $d^{(2)}[5, 4] = -3$
(c) $d^{(3)}[4, 1] = 4$
(d) $d^{(3)}[4, 2] = 11$
(e) $d^{(3)}[4, 5] = 6$', '答案是 (a)(b)(d)。

Floyd-Warshall 的 $d^{(k)}$（∞ 表示不可達）：

$d^{(2)}$（中間點只能用 1、2）：

| | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 1 | 0 | ∞ | ∞ | −5 | 2 |
| 2 | 6 | 0 | ∞ | 1 | 8 |
| 3 | 1 | 7 | 0 | −4 | 3 |
| 4 | ∞ | ∞ | 4 | 0 | ∞ |
| 5 | 2 | −4 | 3 | −3 | 0 |

$d^{(3)}$ 只有第 4 列改變：$4 \to 3$ 之後可以接 3 出發的路徑：

| | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 4 | 5 | 11 | 4 | 0 | 7 |

- (a) 對：$5 \to 2 \to 1$，$-4 + 6 = 2$。
- (b) 對：$5 \to 2 \to 1 \to 4$，$-4 + 6 - 5 = -3$。
- (c) 錯：$4 \to 3 \to 1$，$4 + 1 = 5$。
- (d) 對：$4 \to 3 \to 2$，$4 + 7 = 11$。
- (e) 錯：$4 \to 3 \to 1 \to 5$，$4 + 1 + 2 = 7$。', 'ABD', 12, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 49, 'choice', 'Following the previous question, choose the correct item(s):

(a) $d^{(4)}[1, 2] = 7$
(b) $d^{(4)}[1, 3] = -1$
(c) $d^{(5)}[1, 2] = -2$
(d) $d^{(5)}[3, 2] = -2$
(e) $d^{(5)}[4, 2] = 3$', '答案是 (b)(c)(e)。

$d^{(4)}$ 與 $d^{(5)}$：

| $d^{(4)}$ | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 1 | 0 | 6 | −1 | −5 | 2 |
| 2 | 6 | 0 | 5 | 1 | 8 |
| 3 | 1 | 7 | 0 | −4 | 3 |
| 4 | 5 | 11 | 4 | 0 | 7 |
| 5 | 2 | −4 | 1 | −3 | 0 |

| $d^{(5)}$ | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 1 | 0 | −2 | −1 | −5 | 2 |
| 2 | 6 | 0 | 5 | 1 | 8 |
| 3 | 1 | −1 | 0 | −4 | 3 |
| 4 | 5 | 3 | 4 | 0 | 7 |
| 5 | 2 | −4 | 1 | −3 | 0 |

- (a) 錯：$d^{(4)}[1,2] = 6$（$1 \to 4 \to 3 \to 2$，$-5 + 4 + 7$）。
- (b) 對：$1 \to 4 \to 3$，$-5 + 4 = -1$。
- (c) 對：$1 \to 5 \to 2$，$2 - 4 = -2$。
- (d) 錯：$d^{(5)}[3,2] = -1$（$3 \to 1 \to 5 \to 2$，$1 + 2 - 4$）。
- (e) 對：$4 \to 3 \to 1 \to 5 \to 2$，$4 + 1 + 2 - 4 = 3$。', 'BCE', 12, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 50, 'essay', 'Below is the algorithm AllPairCost which computes the shortest distances between all pairs of vertices $i, j$, where $i \ne j$. Formally, given distances of edges in graph $G$, determine the shortest distances between all pairs of vertices in $G$. Note that the distance of an arbitrary edge in $G$ is non-negative.

(a) Blanks (B3) and (B4) in the algorithm below should be \_\_\_\_\_.

(b) Blank (B5) in the algorithm below should be \_\_\_\_\_.

**Algorithm** AllPairCost

**Input:** a two dimensional array $C$, where $C[i][j]$ denotes the distance of directed edges $(i, j)$ (i.e., the edge from vertex $i$ to vertex $j$).

**Output:** a two dimensional array $D$, where $D[i][j]$ denotes the shortest distance from vertex $i$ to vertex $j$.

```text
1  int i, j, k;
2  for (i = 0; i < n; i++)
3      for (j = 0; j < n; j++)
4          ___(B5)___;
5  for (k = 0; k < n; k++)
6      for (i = 0; i < n; j++)
7          for (j = 0; j < n; j++)
8              if (___(B3)___)
9                  ___(B4)___;
```', '這是 Floyd-Warshall。

**(a)**

- (B3)：`D[i][k] + D[k][j] < D[i][j]`
- (B4)：`D[i][j] = D[i][k] + D[k][j]`

經過 $k$ 比較短，就更新成經過 $k$ 的距離。

**(b)** (B5)：`D[i][j] = C[i][j]`（初始值是直接相連的邊長；沒有邊的設為 ∞，$i = j$ 為 0）。

（第 6 行的 `j++` 應為 `i++`，是原題的筆誤。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 51, 'essay', 'Give a definition for the *reflexive transitive closure matrix* $A^*$ of a directed graph $G$.', '設 $G = (V, E)$，$V = \{1, \ldots, n\}$，$A$ 是 adjacency matrix。reflexive transitive closure matrix $A^*$ 是 $n \times n$ 的 0/1 矩陣：

$$A^*[i][j] = \begin{cases} 1 & \text{若 } i = j \text{，或 } G \text{ 中有一條從 } i \text{ 到 } j \text{ 的路徑} \\ 0 & \text{否則} \end{cases}$$

也就是「長度 $\ge 0$ 的路徑可達」。和 transitive closure $A^+$（長度 $\ge 1$）的差別在於對角線一律為 1。可以寫成 $A^* = I \lor A \lor A^2 \lor \cdots \lor A^{n-1}$（布林運算）。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 52, 'choice', 'The transitive closure matrix of the given directed graph have $k$ elements that are **1**''s. What is true about $k$?

```graph
node 1 0 0
node 4 2 0
node 2 3.2 1
node 0 0 2
node 3 2 2
0 -> 1
1 -> 4
1 -> 3
4 -> 2
3 -> 2
3 -> 0
```

(a) $k \le 6$
(b) $7 \le k \le 10$
(c) $11 \le k \le 14$
(d) $15 \le k \le 18$
(e) $k \ge 19$', '答案是 (d)。

$0 \to 1 \to 3 \to 0$ 是一個 cycle，0、1、3 互相可達，而且都能走到 4、2：

| 起點 | 可到達的頂點 | 個數 |
|---|---|---|
| 0 | 0, 1, 2, 3, 4 | 5 |
| 1 | 0, 1, 2, 3, 4 | 5 |
| 3 | 0, 1, 2, 3, 4 | 5 |
| 4 | 2 | 1 |
| 2 | — | 0 |

transitive closure 共 $k = 16$ 個 1。若用 reflexive transitive closure（對角線全為 1），再加上 2→2、4→4，$k = 18$。兩種定義都落在 $15 \le k \le 18$。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 53, 'essay', 'Let $G$ be a directed graph and $w$ be the edge weights of $G$.

```text
Mystery-Algorithm(G, w)
1. Create G'' where G''.V = G.V ∪ {s},
     G''.E = G.E ∪ {(s, u): for u in G.V}, and
     w(s, u) = 0 for u in G.V
2. if Bellman-Ford(s) == False
       return "The input graph has a negative weight cycle"
   else
       for each vertex v in G''.V:
           h(v) = distance(s, v) computed by the Bellman-Ford
       for each edge (u, v) in G''.E:
           w''(u, v) = w(u, v) + h(u) − h(v)
3. D = new matrix of distances initialized to infinity
   for each vertex u in G.V:
       run Dijkstra(G, w'', u) to compute distance'' (u, v) for all v in G.V
       for each vertex v in G.V:
           D(u, v) = distance'' (u, v) + h(v) − h(u)
   return D
```

(a) What are the function of the above algorithm and its complexity with a Fibonacci heap?

(b) Why Dijkstra algorithm can be used in Step 3? Explain your reason.', '**(a)** 這是 **Johnson''s algorithm**，求 all-pairs shortest paths，允許負權重的邊（有負 cycle 時回報）。

時間：Bellman-Ford $O(VE)$，加上 $|V|$ 次 Dijkstra，每次用 Fibonacci heap 是 $O(E + V \lg V)$：

$$O(VE) + V \cdot O(E + V\lg V) = O(V^2 \lg V + VE)$$

稀疏圖時比 Floyd-Warshall 的 $O(V^3)$ 快。

**(b)** 重新給權重後所有邊都**非負**，而且最短路徑不變。

- **非負**：$h(v) = \delta(s, v)$ 滿足三角不等式 $h(v) \le h(u) + w(u,v)$，所以 $w''(u,v) = w(u,v) + h(u) - h(v) \ge 0$。
- **最短路徑不變**：任一條路徑 $p = v_0 \to v_1 \to \cdots \to v_k$，新權重中間的 $h$ 會前後抵銷：

$$w''(p) = w(p) + h(v_0) - h(v_k)$$

同一對起點、終點的所有路徑都加減同一個常數，所以最短的那條還是最短的，最後再用 $D(u,v) = \text{distance}''(u,v) + h(v) - h(u)$ 還原成原本的長度。

Dijkstra 只要求權重非負，所以可以使用。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 54, 'essay', 'Convert the negative edges of the graph in Fig. 12 to nonnegative ones without changing the properties of the original shortest paths.

```graph
caption Fig. 12
node a 0 0
node b 2.4 0
node c 0 2.2
node d 2.4 2.2
a -> b 6
a -> c 3
b -> d 2
d -> a -7
c -> d 5
d -> c -3
```', '用 Johnson''s algorithm 的 reweighting。

**1. 加一個新頂點 $s$**，連到每個頂點、權重 0，用 Bellman-Ford 求 $h(v) = \delta(s, v)$（圖中沒有負 cycle：$a \to c \to d \to a$ 為 1、$c \to d \to c$ 為 2、$a \to b \to d \to a$ 為 1）：

| $v$ | $a$ | $b$ | $c$ | $d$ |
|---|---|---|---|---|
| $h(v)$ | −7 | −1 | −4 | 0 |

（$h(d) = 0$；$h(a) = h(d) - 7 = -7$；$h(c) = \min(h(d) - 3,\ h(a) + 3) = -4$；$h(b) = h(a) + 6 = -1$。）

**2. 新權重** $w''(u,v) = w(u,v) + h(u) - h(v)$：

| 邊 | $w$ | $w''$ |
|---|---|---|
| $a \to b$ | 6 | $6 - 7 + 1 = 0$ |
| $a \to c$ | 3 | $3 - 7 + 4 = 0$ |
| $b \to d$ | 2 | $2 - 1 - 0 = 1$ |
| $d \to a$ | −7 | $-7 + 0 + 7 = 0$ |
| $c \to d$ | 5 | $5 - 4 - 0 = 1$ |
| $d \to c$ | −3 | $-3 + 0 + 4 = 1$ |

```graph
caption 重新給權重後
node a 0 0
node b 2.4 0
node c 0 2.2
node d 2.4 2.2
a -> b 0
a -> c 0
b -> d 1
d -> a 0
c -> d 1
d -> c 1
```

所有權重都非負。任一條 $u \to v$ 的路徑長度都變成原本的長度加上 $h(u) - h(v)$，同一對起終點加的是同一個常數，所以最短路徑不變。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 55, 'truefalse', 'For the following statement, indicate whether it is true or false. If the statement is true, briefly state why. If the statement is false, explain why or give a counterexample.

Let $G = (V, E)$ be a directed graph with negative-weight edges, but no negative-weight cycles. Then, one can compute all shortest paths from a source $s \in V$ to all $v \in V$ faster than Bellman-Ford using technique of reweighting.', '錯。reweighting 需要的 $h(v)$ 本身就是一組單源最短距離，要先跑一次 Bellman-Ford（$O(VE)$）才能得到。所以對**單源**問題，先 reweighting 再跑 Dijkstra 不會比直接跑 Bellman-Ford 快。

reweighting 的好處在 all-pairs（Johnson''s algorithm）：Bellman-Ford 只跑一次，之後的 $|V|$ 次都改用較快的 Dijkstra。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 56, 'truefalse', 'For the following statement, indicate whether it is true or false. If the statement is true, briefly state why. If the statement is false, explain why or give a counterexample.

Given a weighted directed graph $G = (V, E, w)$ and a shortest path $p$ from $s$ to $t$, if we doubled the weight $w$ of every edge to produce $G_0 = (V, E, w_0)$, then $p$ is also a shortest path in $G_0$.', '對。每條路徑的長度都剛好變成兩倍：$w_0(q) = 2w(q)$。對所有 $s$ 到 $t$ 的路徑 $q$，$w(p) \le w(q)$ 推得 $2w(p) \le 2w(q)$，所以 $p$ 仍然最短。（乘上正數不改變大小順序；加上常數就不一定，因為不同路徑的邊數不同。）', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 57, 'truefalse', 'If some of the edge weights in a graph are negative, the shortest path can be obtained using Dijkstra''s algorithm by first adding a large constant $C$ to each edge weight, where $C$ is large enough that every resulting edge weight will be nonnegative.', '錯。每條邊都加 $C$，一條有 $k$ 條邊的路徑會多出 $kC$，邊數多的路徑被加得比較多，最短路徑可能改變。

反例：$s \to a$ = −2、$a \to t$ = −2、$s \to t$ = −3。原本最短是 $s \to a \to t$（−4）。每條邊加 3：$s \to a \to t$ 變成 2，$s \to t$ 變成 0，最短路徑變成 $s \to t$。

（正確的做法是 Johnson''s algorithm 的 reweighting：$w''(u,v) = w(u,v) + h(u) - h(v)$。）', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 58, 'truefalse', 'The Bellman-Ford algorithm is not suitable if the input graph has negative-weight edges.', '錯。Bellman-Ford 正是用來處理**有負權重邊**的單源最短路徑；只要從起點走不到負 cycle，它就能算出正確的最短距離，而且還能偵測出負 cycle。不適合負邊的是 Dijkstra。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 59, 'truefalse', 'Answer **True** or **False** for the following statement. Give correct answer for False statements.

Let $P$ be a shortest path from some vertex $s$ to some other vertex $t$ in a graph. If the weight of each edge in the graph is increased by one, $P$ remains a shortest path from $s$ to $t$.', '錯。每條邊加 1，路徑長度增加的量等於它的邊數，邊數多的路徑被加得比較多。

反例：$s \to a$ = 1、$a \to t$ = 1、$s \to t$ = 2.5。原本最短是 $P = s \to a \to t$（2）；每條邊加 1 之後 $P$ 變成 4，而 $s \to t$ 變成 3.5，$P$ 不再是最短路徑。

正確的敘述：每條邊的權重都乘上同一個**正數**時，$P$ 仍是最短路徑。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 60, 'truefalse', 'Answer **True** or **False** for the following statement. Give correct answer for False statements.

We can claim that there is a simpler way to reweight edges than the method used in Johnson''s algorithm. Letting $w^* = \min_{(u,v)\in E}\{w(u, v)\}$, just define $\hat{w}(u,v) = w(u, v) - w^*$ for all edges $(u, v) \in E$.', '錯。$\hat w$ 確實非負，但每條邊都加上同一個常數 $-w^*$，一條路徑增加的量和它的邊數成正比，最短路徑可能改變。

反例：$s \to a$ = −1、$a \to t$ = −1、$s \to t$ = −1.5，$w^* = -1.5$。原本最短是 $s \to a \to t$（−2）；改權重後 $s \to a \to t$ 為 1、$s \to t$ 為 0，最短路徑變了。

Johnson 的 $\hat w(u,v) = w(u,v) + h(u) - h(v)$ 讓每條路徑只改變 $h(\text{起點}) - h(\text{終點})$，和經過幾條邊無關，才能保持最短路徑。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 61, 'truefalse', 'The Dijkstra''s algorithm (single run) solves the single-source shortest path problem with positive, zero, or negative edge weights, if there is no negative cycle.', '錯。Dijkstra 要求所有邊權重**非負**。有負邊時，已經取出（認定為最短）的頂點之後可能被更短的路徑更新，結果會錯。例如 $s \to a$ = 2、$s \to b$ = 3、$b \to a$ = −2，Dijkstra 會得到 $d[a] = 2$，正確答案是 1。有負邊、沒有負 cycle 時要用 Bellman-Ford。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 62, 'truefalse', 'The Bellman-Ford algorithm (single run) solves the all-pairs shortest path problem with non-negative edge weights.', '錯。Bellman-Ford 跑一次只解決**單一起點**的最短路徑。all-pairs 要對每個頂點各跑一次（$O(V^2E)$），或改用 Floyd-Warshall、Johnson''s algorithm；權重非負時跑 $|V|$ 次 Dijkstra 即可。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 63, 'truefalse', 'The Floyd-Warshall algorithm (single run) solves the all-pairs shortest path with positive, zero, or negative edge weights, even if there are negative cycles.', '錯。Floyd-Warshall 可以處理負權重的邊，但**不能有負 cycle**：有負 cycle 時，經過它的頂點之間最短路徑沒有定義（可以無限變短）。Floyd-Warshall 能做的是偵測負 cycle：結束後若某個 $d[i][i] < 0$，就代表 $i$ 在負 cycle 上。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 64, 'truefalse', 'Given a directed acyclic graph $G = (V, E)$ where the edge weights are real numbers, Dijkstra''s algorithm can be applied to solve the single-source shortest-path problem in $G$.', '錯。權重是實數，可能有負的，Dijkstra 在有負邊時不保證正確（即使是 DAG）。例如 $s \to a$ = 2、$s \to b$ = 3、$b \to a$ = −2 是 DAG，Dijkstra 會算錯 $d[a]$。

DAG 應該用 DAG-SHORTEST-PATHS：依 topological order 對每條邊 relax 一次，$O(V + E)$，允許負權重。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 65, 'essay', 'The network of roads in NTU can be modeled as a graph $G = (V, E)$, where each node $v_i \in V$ represents a building and each edge $e_{ij} \in E$ represents a road connecting the buildings $v_i$ and $v_j$. Each edge $e_{ij}$ is associated with a positive weight $w_{ij}$, i.e., $w_{ij} > 0$.

(a) Consider all roads are bidirectional. Before an earthquake, it is possible to travel between any pair of buildings. However, after the earthquake, all of the roads are damaged and closed until repairs are completed. Suppose the weight $w_{ij}$ indicates the time required to repair the corresponding road $e_{ij}$. Assume that all roads are fixed at the same time. Given two buildings $v_a$ and $v_b$, please propose an efficient algorithm to determine a path starting from $v_a$ to $v_b$ that can be fixed in the smallest amount of time. Analyze the time complexity of your algorithm.

(b) Consider all roads are directional but we don''t know their directions in $G$. Suppose the weight $w_{ij}$ indicates the time required to travel from the building $v_i$ to the building $v_j$. Given two buildings $v_a$ and $v_b$ and the following two different conditions, for each condition, please propose an efficient algorithm to determine the directions of the roads in $G$ so that the time to travel from $v_a$ to $v_b$ is minimum. Assume that $v_b$ is reachable from $v_a$ in $G$.

(1) Consider all edges have equal weights. Your algorithm should run in linear time.

(2) Consider the edges might have different weights. Analyze the time complexity of your algorithm in this condition.', '**(a)** 所有道路同時開始修，一條路徑可以通行的時間是路徑上**最大**的 $w$。要找的是「最大邊最小」的路徑（minimax / bottleneck path）。

做法：求 $G$ 的 MST，$v_a$ 到 $v_b$ 在 MST 上的唯一路徑就是答案。（MST 上任兩點之間的路徑，其最大邊在所有路徑中是最小的，理由同 cut property。）

用 Kruskal 為 $O(E \log V)$，用 Prim + Fibonacci heap 為 $O(E + V \log V)$；再用 BFS 在樹上找路徑 $O(V)$。

也可以直接修改 Dijkstra：$d[v]$ 改成「到 $v$ 的路徑上最大邊的最小值」，relaxation 改成 $d[v] \gets \min(d[v], \max(d[u], w(u,v)))$，時間相同。

**(b)** 先把 $G$ 當作無向圖求 $v_a$ 到 $v_b$ 的最短路徑 $P$，再讓 $P$ 上的每條邊都朝 $v_b$ 的方向，其他邊的方向任意。這樣 $v_a$ 到 $v_b$ 的時間就是無向圖中的最短距離，而任何定向都不可能比它更短（定向後的路徑也是無向圖中的路徑）。

1. 權重都相同：用 **BFS** 找最短路徑，$O(V + E)$，線性時間。
2. 權重不同（皆為正）：用 **Dijkstra**，Fibonacci heap 為 $O(E + V \log V)$，binary heap 為 $O(E \log V)$。定向只需 $O(E)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 66, 'essay', 'Apply Dijkstra''s algorithm to the graph shown in the following Fig. 1 and determine the shortest distance from vertex $b$ to each of the other vertices in the graph.

```graph
caption Fig. 1
node c 1.4 0.6
node f 5 0.6
node g 6.6 1.5
node a 0 2.8
node b 2.2 2.8
node h 6 3
f -> a 11 bend=0.35
f -> c 7
c -> f 6
c -> h 11 @0.35
a -> c 6
b -> c 4
b -> a 3
a -> b 5
b -> h 7
f -> g 9
h -> f 9
f -> h 4
h -> g 4
g -> h 5
h -> a 11 bend=-0.2
a -> g 17 bend=0.55
```', '從 $b$ 出發：

| 取出 | $a$ | $c$ | $f$ | $g$ | $h$ |
|---|---|---|---|---|---|
| $b$ (0) | 3 | 4 | ∞ | ∞ | 7 |
| $a$ (3) | — | 4 | ∞ | 20 | 7 |
| $c$ (4) | — | — | 10 | 20 | 7 |
| $h$ (7) | — | — | 10 | 11 | — |
| $f$ (10) | — | — | — | 11 | — |
| $g$ (11) | — | — | — | — | — |

最短距離：$a$ = 3、$c$ = 4、$h$ = 7、$f$ = 10（$b \to c \to f$）、$g$ = 11（$b \to h \to g$）。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 67, 'essay', 'Given an edge-weighted directed graph, please answer the following questions.

```graph
node 4 0 0
node 1 4.2 0
node 3 1.7 1.1
node 0 5.6 1.2
node 5 0 2.5
node 2 4 2.5
1 -> 4 10
4 -> 3 15
1 -> 5 30 @0.3
5 -> 4 10
5 -> 3 4
2 -> 3 4
2 -> 5 10
0 -> 2 15
1 -> 0 2
0 -> 1 20
```

(a) Perform Dijkstra''s algorithm to determine the shortest path from vertex 0 to each of the other vertices. Please list the vertices in the order they are processed by the algorithm.

(b) Perform a breadth-first traversal of the graph, starting with vertex 0. Select the smallest edge first, when appropriate.', '**(a)** 處理順序：**0, 2, 3, 1, 5, 4**

| 取出 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 0 (0) | 20 | 15 | ∞ | ∞ | ∞ |
| 2 (15) | 20 | — | 19 | ∞ | 25 |
| 3 (19) | 20 | — | — | ∞ | 25 |
| 1 (20) | — | — | — | 30 | 25 |
| 5 (25) | — | — | — | 30 | — |
| 4 (30) | — | — | — | — | — |

最短距離：1 = 20、2 = 15、3 = 19、4 = 30、5 = 25。

**(b)** BFS 順序：**0, 2, 1, 3, 5, 4**

- 0 的出邊：2 (15)、1 (20)，先 2 後 1。
- 2 的出邊：3 (4)、5 (10)。
- 1 的出邊：0 (2) 已拜訪、4 (10)、5 (30) 已發現 → 發現 4。
- 3、5、4 沒有新的頂點。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 68, 'essay', 'Given a directed graph, please answer the following questions.

```graph
node A 0 1.3
node B 2 1.3
node E 4 0
node C 4 1.3
node D 2 2.6
node F 6 1.3
A -> B 2
A -> D 8
B -> E 5
B -> C 3
D -> C 1
E -> F 4
C -> F 6
```

(a) Perform Dijkstra''s algorithm to determine the shortest path from vertex $A$ to each of the other vertices. Please list the vertices in the order they are processed by the algorithm.

(b) Perform a depth-first traversal of the graph, starting with vertex $A$. Select the smallest edge first, when appropriate.

(c) What is a topological ordering of the above graph? You must explain the approach.', '**(a)** 處理順序：**A, B, C, E, D, F**

| 取出 | B | C | D | E | F |
|---|---|---|---|---|---|
| A (0) | 2 | ∞ | 8 | ∞ | ∞ |
| B (2) | — | 5 | 8 | 7 | ∞ |
| C (5) | — | — | 8 | 7 | 11 |
| E (7) | — | — | 8 | — | 11 |
| D (8) | — | — | — | — | 11 |
| F (11) | — | — | — | — | — |

**(b)** DFS 順序：**A, B, C, F, E, D**

$A$ 先走 $B$(2)；$B$ 先走 $C$(3)；$C \to F$；退回 $B$ 走 $E$(5)，$E \to F$ 已拜訪；退回 $A$ 走 $D$(8)，$D \to C$ 已拜訪。

**(c)** 一組 topological order：**A, B, D, C, E, F**

做法（Kahn''s algorithm）：反覆取出 in-degree 為 0 的頂點，並刪掉它的出邊。

1. 只有 $A$ 的 in-degree 為 0 → 取 $A$。
2. $B$、$D$ 變成 0 → 取 $B$，再取 $D$。
3. $C$、$E$ 變成 0 → 取 $C$、$E$。
4. 最後取 $F$。

也可以用 DFS 的 finishing time 由大到小排列：由 (b) 的 DFS，完成順序為 F, C, E, B, D, A，反過來是 **A, D, B, E, C, F**，同樣合法。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 69, 'choice', 'Below is the Bellman-Ford Shortest Path (BFSP) algorithm, whose input is a positively weighted digraph, and whose output is the distance (or accumulated weight) of the shortest path from the source node to every node. Choose all items that all together make the algorithm a negative cycle detection algorithm, whose input is a weighted digraph $G$ in which weights may be negative or positive, and whose output is "yes" if graph $G$ has cycles of negative weights; otherwise, "no".

**Algorithm** BFSP

**Input:** a weighted digraph $G = (V, E)$, where the weight of each edge $(x, y)$ in $E$ is represented by $w[x][y]$, $w[x][y] > 0$, and a source node $s$, $s \in V$

**Output:** the distance of the shortest path from the source node to every node

```text
1. d[s] ← 0;  d[u] ← ∞ for each u ≠ s
2. for i ← 1 to |V| − 1 do
3.     for every edge (x, y) in E do
4.         if d[y] > d[x] + w[x][y] then
5.             d[y] ← d[x] + w[x][y]
6. return d
```

(a) replace "$w[x][y] > 0$" with "$w[x][y] > 0$ or $w[x][y] < 0$" in the **Input** section
(b) replace the **Output** with "yes" if graph $G$ has cycles of negative weights; otherwise, "no"
(c) replaces line 2 with `2. for i ← 1 to |V| do`
(d) replaces line 6 with: `6. if d[u] > 0 for each u ≠ s then return "yes" else return "no"`
(e) replaces line 6 with: `6. for every edge (x, y) in E do: if d[y] > d[x] + w[x][y] then return "yes"; 9. return "no"`', '答案是 (a)(b)(e)。

- (a)(b)：輸入要允許負權重，輸出改成 yes／no，規格才會符合。
- (c) 不需要：$|V| - 1$ 輪就足以讓所有最短距離收斂（若沒有負 cycle）。
- (d) 錯：$d[u] > 0$ 和有沒有負 cycle 無關。
- (e) 對：做完 $|V| - 1$ 輪後若還有邊可以 relax，代表存在從 $s$ 可達的負 cycle。這就是標準 Bellman-Ford 的最後一步。', 'ABE');
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (13, 7, 70, 'The Floyd-Warshall algorithm is a famous algorithm to solve the all-pairs shortest-paths problem on a weighted graph $G = (V, E)$. The algorithm gives a recursive formula to compute $d^{(k)}[i, j]$, the length of a shortest path from $i$ to $j$ using only vertices with indices $\le k$. Here it is assumed that the vertex set $V = \{1, 2, \ldots, n\}$ if the given graph contains $n$ vertices. Now if the given graph has 5 vertices and the edges: (1, 2, 3), (1, 3, 8), (1, 5, −4), (2, 4, 1), (2, 5, 7), (3, 2, 4), (4, 1, 2), (4, 3, −5), (5, 4, 6), where each triple $(i, j, t)$ represents there is an edge directed from $i$ to $j$ with weight $t$.

```graph
node 1 0 0.8
node 2 2.2 0
node 3 4.4 0.8
node 5 0.8 2.8
node 4 3.6 2.8
1 -> 2 3
1 -> 3 8 @0.3
1 -> 5 -4
2 -> 4 1 @0.35
2 -> 5 7 @0.35
3 -> 2 4
4 -> 1 2 @0.3
4 -> 3 -5
5 -> 4 6
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 70, 'choice', 'After the execution of the algorithm, the value $d^{(4)}[2, 3] =$

(a) −4
(b) −2
(c) −1
(d) 2
(e) 3', '答案是 (a) −4。

$d^{(4)}[2,3]$ 只能經過 1–4。路徑 $2 \to 4 \to 3$：$1 + (-5) = -4$，是最短的。

計算過程中第 2 列的變化：$d^{(0)}[2,\cdot] = (\infty, 0, \infty, 1, 7)$，經過 $k = 1, 2, 3$ 都不變，$k = 4$ 時

$$d^{(4)}[2,1] = 1 + 2 = 3, \quad d^{(4)}[2,3] = 1 - 5 = -4, \quad d^{(4)}[2,5] = 1 + 2 - 4 = -1$$', 'A', 13, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 70, 'choice', 'Following the previous question, the value $d^{(5)}[1, 4] =$

(a) −4
(b) −2
(c) −1
(d) 2
(e) 3', '答案是 (d) 2。

$1 \to 5 \to 4$：$-4 + 6 = 2$。$d^{(4)}[1,4] = 4$（$1 \to 2 \to 4$），加入中間點 5 之後變成 2。

完整的 $d^{(5)}$：

| | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 1 | 0 | 1 | −3 | 2 | −4 |
| 2 | 3 | 0 | −4 | 1 | −1 |
| 3 | 7 | 4 | 0 | 5 | 3 |
| 4 | 2 | −1 | −5 | 0 | −2 |
| 5 | 8 | 5 | 1 | 6 | 0 |', 'D', 13, 2);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (14, 7, 71, 'Below is the algorithm AllPairCost which computes the shortest distances between all pairs of vertices $i, j$, where $i \ne j$. Formally, given distances of edges in graph $G$, determine the shortest distances between all pairs of vertices in $G$. Note that the distance of an arbitrary edge in $G$ is non-negative.

**Algorithm** AllPairCost

**Input:** a two dimensional array $C$, where $C[i][j] > 0$ denotes the distance of directed edge $(i, j)$ (i.e., the edge from vertex $i$ to vertex $j$).

**Output:** a two dimensional array $D$, where $D[i][j]$ denotes the shortest distance from vertex $i$ to vertex $j$.

```text
1 int i, j, k;
2 for (i = 0; i < n; i++)
3     for (j = 0; j < n; j++)
4         D[i][j] = C[i][j];
5 for (k = 0; k < n; k++)
6     for (i = 0; i < n; i++)
7         for (j = 0; j < n; j++)
8             if (___(B7)___)
9                 ___(B8)___;
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 71, 'choice', 'Blank (B7) in the algorithm above should be

(a) $D[i][j] < D[i-1][k] + D[k][j-1]$
(b) $D[i][j] < D[i][k] + D[k][j]$
(c) $D[i][j] < D[i][k+1] + D[k+1][j]$
(d) $D[i][j] < D[i][k] + D[j][k]$
(e) $D[i][j] < D[i-1][j-1]$', '答案是 (b)。

Floyd-Warshall：若經過 $k$ 比目前的 $D[i][j]$ 短，就更新。條件是 $D[i][j] > D[i][k] + D[k][j]$。

（五個選項的不等號都寫成 $<$，依 Floyd-Warshall 的意思應為 $>$，原題應是筆誤；選項中只有 (b) 的運算式正確。）', 'B', 14, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 71, 'choice', 'Blank (B8) in the algorithm above should be

(a) $D[i][j] = D[i-1][k] + D[k][j-1]$
(b) $D[i][j] = D[i][k] + D[k][j]$
(c) $D[i][j] = D[i][k+1] + D[k+1][j]$
(d) $D[i][j] = D[i][k] + D[j][k]$
(e) $D[i][j] = D[i-1][j-1]$', '答案是 (b)。把 $D[i][j]$ 更新成經過 $k$ 的長度 $D[i][k] + D[k][j]$。', 'B', 14, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 71, 'choice', 'Which of the following statements is true?

(a) For two non-adjacent vertices $u$ and $v$, $C[u][v]$ should be 0
(b) Algorithm AllPairCost is applicable to graphs with cycles
(c) Algorithm AllPairCost is applicable to undirected graphs
(d) Algorithm AllPairCost is applicable to graphs with multiple edges (i.e., two or more edges are incident to the same two vertices)
(e) All of the above', '答案是 (b)(c)。

- (a) 錯：沒有邊時應設為 ∞，設成 0 會被當成距離 0 的捷徑。
- (b) 對：權重都是正的，不會有負 cycle，有 cycle 沒有關係。
- (c) 對：無向邊當成兩條方向相反、權重相同的有向邊，$C$ 對稱即可。
- (d) 錯：輸入 $C[i][j]$ 只能存一個值，無法直接表示多重邊（需先自行取最小的那條才能使用）。
- (e) 錯：(a) 不成立。', 'BC', 14, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (7, 72, 'essay', 'Let $G = (V, E)$ be the following graph. Use Floyd-Warshall algorithm to find the $5 \times 5$ matrix of shortest-path lengths $\delta(i, j)$ for all $i, j \in V$.

（原圖節點沒有標號、邊上沒有權重；以下依位置把節點標成 1–5，並視每條邊長度為 1。）

```graph
node 1 2 0
node 2 4.2 0.3
node 3 0 1.6
node 4 2 2.9
node 5 4.2 3
1 -> 2
2 -> 1
1 -> 3
3 -> 1
1 -> 4
2 -> 4
2 -> 5
4 -> 3
4 -> 5
5 -> 4
```', '初始 $D^{(0)}$ 是 adjacency matrix（有邊為 1、沒有邊為 ∞、對角線 0），依 $k = 1, \ldots, 5$ 更新 $D[i][j] = \min(D[i][j],\ D[i][k] + D[k][j])$，最後得到：

| $\delta(i,j)$ | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 1 | 0 | 1 | 1 | 1 | 2 |
| 2 | 1 | 0 | 2 | 1 | 1 |
| 3 | 1 | 2 | 0 | 2 | 3 |
| 4 | 2 | 3 | 1 | 0 | 1 |
| 5 | 3 | 4 | 2 | 1 | 0 |

例如 $\delta(5, 2) = 4$：$5 \to 4 \to 3 \to 1 \to 2$；$\delta(3, 5) = 3$：$3 \to 1 \to 4 \to 5$（或 $3 \to 1 \to 2 \to 5$）。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (15, 7, 73, 'A directed graph with edges $(u \to v)$ is defined as follows. The entry in row $v$ and column $u$ is the weight of edge $(u \to v)$; 0 means there is no edge (except on the diagonal).

| $v \backslash u$ | 1 | 2 | 3 |
|---|---|---|---|
| 1 | 0 | 0 | 0 |
| 2 | 20 | 0 | −30 |
| 3 | 40 | 0 | 0 |');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 73, 'essay', 'What is the name of such representation?', '**Adjacency matrix**（加權的 adjacency matrix，也稱 cost matrix）。

這張表的列是終點 $v$、行是起點 $u$，所以它是一般 adjacency matrix 的轉置。圖中的邊為 $1 \to 2$ (20)、$1 \to 3$ (40)、$3 \to 2$ (−30)。', NULL, 15, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (7, 73, 'essay', 'What does Johnson''s algorithm do to such graph, and what is the result? Write down your process.', 'Johnson''s algorithm 先用 reweighting 把負邊變成非負，再對每個頂點跑 Dijkstra。

**1.** 加入新頂點 $s$，連到 1、2、3，權重 0。用 Bellman-Ford 求 $h(v) = \delta(s, v)$：

$$h(1) = 0, \quad h(3) = 0, \quad h(2) = \min(0,\ 0 + 20,\ 0 - 30) = -30$$

沒有負 cycle。

**2.** 重新給權重 $w''(u,v) = w(u,v) + h(u) - h(v)$：

| 邊 | $w$ | $w''$ |
|---|---|---|
| $1 \to 2$ | 20 | $20 + 0 + 30 = 50$ |
| $1 \to 3$ | 40 | $40 + 0 - 0 = 40$ |
| $3 \to 2$ | −30 | $-30 + 0 + 30 = 0$ |

**3.** 對每個頂點用 $w''$ 跑 Dijkstra，再還原 $\delta(u,v) = \delta''(u,v) - h(u) + h(v)$：

| $\delta(u,v)$ | 1 | 2 | 3 |
|---|---|---|---|
| 1 | 0 | 10 | 40 |
| 2 | ∞ | 0 | ∞ |
| 3 | ∞ | −30 | 0 |

例如 $\delta''(1,2) = \min(50,\ 40 + 0) = 40$，還原為 $40 - 0 + (-30) = 10$，也就是 $1 \to 3 \to 2$（$40 - 30$）。', NULL, 15, 2);

INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (8, 1, 'essay', 'Computational geometry has applications in a number of fields such as computer graphics, computer vision, robotics, molecular modeling and statistics. We consider the following problems of computational geometry in 2D space where the points are specified by their $x$ and $y$ coordinates, $p_i = (x_i, y_i)$.

(a) Give an algorithm to determine whether two line segments intersect. The inputs are segments $\overline{p_1p_2}$ and $\overline{p_3p_4}$, and the algorithm returns TRUE if the two segments intersect and FALSE if they do not.

(b) Give an *efficient* algorithm to determine whether any two line segments in a set of segments intersect. Please describe the key ideas and discuss its time complexity.', '**(a)** 用外積判斷方向（不需要除法）。

$$\text{DIRECTION}(p_i, p_j, p_k) = (p_k - p_i) \times (p_j - p_i) = (x_k - x_i)(y_j - y_i) - (x_j - x_i)(y_k - y_i)$$

正負號表示 $p_k$ 在有向線段 $p_i p_j$ 的哪一側，0 表示三點共線。

```text
SEGMENTS-INTERSECT(p1, p2, p3, p4)
    d1 ← DIRECTION(p3, p4, p1)
    d2 ← DIRECTION(p3, p4, p2)
    d3 ← DIRECTION(p1, p2, p3)
    d4 ← DIRECTION(p1, p2, p4)
    if d1, d2 異號 and d3, d4 異號      // 互相跨越
        return TRUE
    if d1 = 0 and ON-SEGMENT(p3, p4, p1) return TRUE
    if d2 = 0 and ON-SEGMENT(p3, p4, p2) return TRUE
    if d3 = 0 and ON-SEGMENT(p1, p2, p3) return TRUE
    if d4 = 0 and ON-SEGMENT(p1, p2, p4) return TRUE
    return FALSE
```

`ON-SEGMENT` 檢查共線的點是否落在線段的 bounding box 內。兩線段相交，若且唯若各自跨越對方所在的直線，或有端點落在另一條線段上。時間 $O(1)$。

**(b)** **Sweep line**（Shamos–Hoey），$O(n \log n)$。

- 把 $2n$ 個端點依 $x$ 座標排序，當作事件；一條垂直的掃描線由左往右移動。
- 用平衡二元搜尋樹（如紅黑樹）維護目前和掃描線相交的線段，依它們在掃描線上的 $y$ 由下到上排序。
- 遇到左端點：插入線段，檢查它和**上下相鄰**的兩條線段是否相交。
- 遇到右端點：刪除線段前，檢查它原本上下相鄰的兩條線段是否相交。
- 一旦發現相交就回傳 TRUE；掃完都沒有則回傳 FALSE。

**關鍵觀察**：若有兩條線段相交，在交點左邊某個位置，它們在掃描線上一定是相鄰的，所以只需要檢查相鄰的線段。

**時間**：排序 $O(n \log n)$；共 $2n$ 個事件，每個事件做常數次樹的操作與相交測試，每次 $O(\log n)$。總共 $O(n \log n)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (8, 2, 'essay', 'The constrained 1-center problem: Given $n$ planar points and a straight line $L$, find a smallest circle, whose center is restricted to lying on $L$, to cover these $n$ points. The following lists an algorithm for solving this problem. Evaluate the time complexity, $T(n)$, of this algorithm using the recurrence relation of $T(n)$.

Input: $n$ points and a straight line $L : y = y''$.

Output: The constrained 1-center on $L$.

Step 1. If $n$ is no more than 2, solve this problem by a brute-force method.

Step 2. Form disjoint pairs of points $(p_1, p_2), (p_3, p_4), \ldots, (p_{n-1}, p_n)$. If $n$ is odd, let the final pair be $(p_n, p_1)$.

Step 3. For each pair of points, $(p_i, p_{i+1})$, find the points $x_{i,i+1}$ on $L$ such that $d(p_i, x_{i,i+1}) = d(p_{i+1}, x_{i,i+1})$.

Step 4. Find the median of the $\lceil n/2 \rceil$ numbers of $x_{i,i+1}$''s. Denote it as $x_m$.

Step 5. Calculate the distance between $p_i$ and $x_m$ for all $i$. Let $p_j$ be the point which is the farthest from $x_m$. Let $x_j$ denote the projection of $p_j$ onto $L$. If $x_j$ is to the left (right) of $x_m$, then the optimal solution, $x^*$, must be to the left (right) of $x_m$.

Step 6. If $x^* < x_m$, for each $x_{i,i+1} > x_m$, prune the point $p_i$ if $p_i$ is closer to $x_m$ than $p_{i+1}$; otherwise prune the point $p_{i+1}$. If $x^* > x_m$, for each $x_{i,i+1} < x_m$, prune the point $p_i$ if $p_i$ is closer to $x_m$ than $p_{i+1}$; otherwise prune the point $p_{i+1}$.

Step 7. Go to Step 1.', '$T(n) = T(3n/4) + O(n)$，解得 $T(n) = O(n)$。

這是 **prune-and-search**。每一輪：

- Step 2–3：配成 $\lceil n/2 \rceil$ 對、算出每對的垂直平分線與 $L$ 的交點，$O(n)$。
- Step 4：用線性時間的 selection 找中位數，$O(n)$。
- Step 5：算所有點到 $x_m$ 的距離，$O(n)$。
- Step 6：$x^*$ 在 $x_m$ 的某一側，另一側的交點約有 $n/4$ 個（中位數的一半），每一對都可以刪掉一個點（它不可能是決定最佳圓的最遠點），共刪掉約 $n/4$ 個點，$O(n)$。

每輪花 $O(n)$，剩下 $3n/4$ 個點：

$$T(n) = T\!\left(\tfrac{3n}{4}\right) + cn \le cn\left(1 + \tfrac34 + \left(\tfrac34\right)^2 + \cdots\right) = 4cn$$

所以 $T(n) = O(n)$。', NULL);

INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 1, 'essay', 'If someone gives a polynomial algorithm for an NP-hard problem, what conclusions you can draw from this fact?', '可以推得 **P = NP**。

NP-hard 的定義是：所有 NP 問題都能在多項式時間內 reduce 到它。若某個 NP-hard 問題 $X$ 有多項式時間演算法，任何 NP 問題 $Y$ 都可以先在多項式時間內轉成 $X$ 的實例，再用 $X$ 的演算法求解，總時間仍是多項式，所以 $Y \in$ P。因此 NP $\subseteq$ P，又 P $\subseteq$ NP，得 P = NP。

連帶地，所有 NP-complete 問題（SAT、TSP、Hamiltonian cycle、vertex cover……）都有多項式時間演算法。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 2, 'truefalse', 'If any problem in NP can be solved in linear time, then all problems in NPC can be solved in polynomial time.', '錯。P $\subseteq$ NP，NP 裡本來就有很多能在線性時間解決的問題（例如判斷一個數是不是偶數），它們有線性時間解法並不代表 NP-complete 問題變簡單。

要推出「所有 NPC 都能多項式時間解決」，條件必須是**某個 NP-complete（或 NP-hard）問題**能在多項式時間內解決。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 3, 'truefalse', 'If any problem in NPC can be solved in linear time, then P = NP = NPC.', '錯。前半成立：某個 NPC 問題有線性（多項式）時間解法，可以推得 P = NP。

但 NPC 不會等於 P：$\emptyset$ 和 $\Sigma^*$ 這兩個 trivial 的語言在 P 裡，卻不可能是 NP-complete（沒有任何非 trivial 的語言能 reduce 到它們，因為 reduction 必須把 yes 實例對應到 yes、no 實例對應到 no）。所以 P = NP 時，NPC = P $- \{\emptyset, \Sigma^*\}$，仍然不等於 P。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 4, 'truefalse', 'Let $A$ be a problem that belongs to NP. Explain whether or not the following statement is true.

There is no polynomial-time algorithm for $A$.', '錯。P $\subseteq$ NP，屬於 NP 只代表答案可以在多項式時間內**驗證**，不代表它很難。例如「最短路徑長度是否 $\le k$」屬於 NP，也屬於 P，有多項式時間演算法。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 5, 'truefalse', 'Let $A$ be a problem that belongs to NP. Explain whether or not the following statement is true.

If $A$ can be solved in polynomial time, then P = NP.', '錯。只有當 $A$ 是 **NP-complete**（或 NP-hard）時才能推出 P = NP。一般的 NP 問題（例如 sorting 的判定版本、2-SAT）本來就在 P 裡，它們有多項式時間演算法不能說明任何事。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 6, 'truefalse', 'True or false. If the statement is false, correct the wrong part.

If a problem X can be reduced to a known NP-hard problem, then X must be NP-hard.', '錯，reduction 的方向反了。應改為：**If a known NP-hard problem can be reduced to a problem X, then X must be NP-hard.**

$X \le_p Y$ 表示「$X$ 不比 $Y$ 難」。把 $X$ reduce 到 NP-hard 問題，只說明 $X$ 不比它難，$X$ 可能很簡單（例如任何 P 問題都能 reduce 到 SAT）。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 7, 'choice', 'Choose the correct statement(s):

(a) If we can solve a problem X with a polynomial time-complexity non-deterministic algorithm, then X is an NP problem.
(b) If X is an NP-hard problem, then every NP problem can polynomially reduce to X.
(c) Let X be an NP-hard problem. If X can be solved by a deterministic algorithm with polynomial time complexity in the worst case, then every NP problem can be solved by a deterministic algorithm with polynomial time complexity in the worst case.
(d) Let X be an NP-hard problem. If a problem Y can polynomially reduce to X, then Y is NP-hard.
(e) Let X be an NP-hard problem. If X can polynomially reduce to a problem Y, then Y is NP-hard.', '答案是 (a)(b)(c)(e)。

- (a) 對：這就是 NP 的定義（nondeterministic polynomial time）。
- (b) 對：NP-hard 的定義。
- (c) 對：所有 NP 問題先 reduce 到 $X$ 再用 $X$ 的演算法解，總時間仍是多項式（P = NP）。
- (d) 錯：方向反了，$Y \le_p X$ 只代表 $Y$ 不比 $X$ 難。
- (e) 對：任何 NP 問題 $Z \le_p X \le_p Y$，reduction 可以串接，所以 $Y$ 是 NP-hard。', 'ABCE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 8, 'choice', 'Choose the correct statement(s):

(a) If X is an NP-complete problem, then X is an NP problem.
(b) If X is an NP-complete problem, then X is NP-hard.
(c) Let X be an NP-complete problem. If X can polynomially reduce to a problem Y, then Y is NP-complete.
(d) Let X be an NP-complete problem. If a problem Y can polynomially reduce to X, then Y is NP-complete.
(e) Let X be an NP-complete problem. If X can polynomially reduce to a problem Y, then Y is NP-hard.', '答案是 (a)(b)(e)。

NP-complete = 屬於 NP 而且是 NP-hard。

- (a)(b) 對：直接由定義。
- (c) 錯：只能推得 $Y$ 是 NP-hard；$Y$ 不一定在 NP 裡（例如 halting problem），所以不一定是 NP-complete。
- (d) 錯：方向反了，$Y$ 可能是 P 問題。
- (e) 對：reduction 可以串接。', 'ABE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 9, 'truefalse', 'Determine whether the following statement is correct or not and also justify your reasons.

An NP-complete problem is also an NP-hard problem.', '對。NP-complete 的定義是「屬於 NP，而且是 NP-hard」，所以 NP-complete $\subseteq$ NP-hard。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 10, 'truefalse', 'Determine whether the following statement is correct or not and also justify your reasons.

The complexity class NP is the class of languages that cannot be solved by any polynomial-time algorithm.', '錯。NP 是「可以在多項式時間內**驗證**（或用非決定性機器在多項式時間內解決）」的語言。P $\subseteq$ NP，所以 NP 裡有很多能在多項式時間內解決的問題；NP 中的問題是否都不能在多項式時間內解決（P ≠ NP）至今仍是未解問題。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 11, 'truefalse', 'Determine whether the following statement is correct or not and also justify your reasons.

To prove that a decision problem X is NP-complete, we needs to 1) show that X is in NP, and 2) reduce X to any known NP-complete problem', '錯，第 2 步方向反了。應該是把**已知的 NP-complete 問題 reduce 到 X**（$Y \le_p X$），證明 X 至少和它一樣難。把 X reduce 到 NP-complete 問題只說明 X 不比它難。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 12, 'truefalse', 'Determine whether the following statement is correct or not and also justify your reasons.

There exists a 3-approximation algorithm for TSP (travelling Salesman Problem)', '錯。一般的 TSP（距離不滿足三角不等式）除非 P = NP，否則**不存在**任何常數 $\rho$ 的 $\rho$-approximation 演算法。

證明概要：若有 $\rho$-approximation，可以用來解 Hamiltonian cycle：圖中有的邊距離設為 1，沒有的邊設為 $\rho n + 1$。有 Hamiltonian cycle 時最佳解為 $n$，近似解 $\le \rho n$；沒有時任何巡迴都至少 $\rho n + 1$。比較近似解和 $\rho n$ 就能判斷，與 Hamiltonian cycle 是 NP-complete 矛盾。

（滿足三角不等式的 metric TSP 才有 2-approximation（MST）和 1.5-approximation（Christofides）。）', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 13, 'choice', 'Which of the following problem is NOT NP-complete?

(a) 3 Coloring problem
(b) Hamilton cycle problem
(c) Euler tour
(d) Clique problem', '答案是 (c) Euler tour。

連通圖有 Euler tour 若且唯若每個頂點的 degree 都是偶數，檢查只要 $O(V + E)$，屬於 P。其他三個都是 NP-complete。', 'C');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 14, 'essay', 'How can we prove the given problem is NP-complete?', '要證明問題 $X$ 是 NP-complete，需要兩步：

1. **$X \in$ NP**：給一組 certificate（例如 Hamiltonian cycle 的頂點順序），說明可以在多項式時間內驗證它是否正確。
2. **$X$ 是 NP-hard**：挑一個已知的 NP-complete 問題 $Y$（例如 SAT、3-SAT、CLIQUE、VERTEX-COVER、HAM-CYCLE），給出一個多項式時間的轉換 $f$，把 $Y$ 的實例 $y$ 轉成 $X$ 的實例 $f(y)$，並證明

$$y \text{ 是 yes 實例} \iff f(y) \text{ 是 yes 實例}$$

也就是 $Y \le_p X$。因為所有 NP 問題都能 reduce 到 $Y$，再串接到 $X$，所以 $X$ 是 NP-hard。

注意 reduction 的方向：是從**已知的 NPC 問題**轉到 $X$。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (16, 9, 15, '**Problem I:** Given a graph $G = (V, E)$, is there a minimum-degree spanning tree $T$ of maximum degree two, where the minimum-degree means that the maximum degree is minimized?

**Problem II:** Given an undirected graph and a positive integer $K$, is there a path of length at most $K$, where each edge has weight 1 and each vertex is visited exactly once?

**Problem III:** Given an undirected graph and a positive integer $K$, is there a path of length at least $K$, where each edge has weight 1 and each vertex is visited at most once?');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 15, 'choice', 'Which of the following statements is wrong?

(a) A problem is NP-complete, if it belongs to the class NP and all the other members in NP can be reduced to it in polynomial time.
(b) Problem I belongs to NP.
(c) Problem II belongs to NP.
(d) Problem III is NP-complete.
(e) If we change the graph in Problem III to directed graph, then it belongs to P.', '答案是 (e)。

- Problem I：最大 degree 為 2 的 spanning tree 就是 Hamiltonian path，Problem I 等於問「有沒有 Hamiltonian path」。
- Problem II：每個頂點恰好經過一次的路徑就是 Hamiltonian path，長度固定為 $|V| - 1$，也等於 Hamiltonian path 問題。
- Problem III：最長簡單路徑（longest path）的判定版本，NP-complete。

(a)(b)(c)(d) 都對。(e) 錯：有向圖的 longest simple path 一樣是 NP-complete（$K = |V| - 1$ 就是有向的 Hamiltonian path）。', 'E', 16, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 15, 'choice', 'Which of the followings is wrong?

(a) If a spanning tree has the maximum degree as 2, then it is a Hamiltonian path.
(b) If problem III can be solved in polynomial time, then we can find a Hamiltonian path in polynomial time.
(c) Problem I can be solved with the Prim''s algorithm.
(d) A graph can have more than one spanning tree.
(e) If P = NP, then Problem II can be solved in polynomial time.', '答案是 (c)。

Problem I 等價於 Hamiltonian path，是 NP-complete；Prim 只能找最小**總權重**的 spanning tree，無法控制最大 degree。

- (a) 對：連通、無 cycle、每點 degree ≤ 2 的樹就是一條路徑，而且經過所有頂點。
- (b) 對：取 $K = |V| - 1$ 就是在問 Hamiltonian path；判定版本能解，搭配 self-reduction（逐一試著刪邊）也能找出路徑。
- (d) 對。
- (e) 對：Problem II 在 NP 裡。', 'C', 16, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 15, 'choice', 'Continuing the previous question, which of the followings is wrong?

(a) Problem II can be solved with the Floyd-Warshall algorithm.
(b) An algorithm for Problem III can be used to find the longest path of a graph.
(c) If there is an algorithm that can find the longest path in a graph in polynomial time, then problem III can be solved in polynomial time.
(d) Problem III can be reduced to Problem II by making each weight negative and thus can be solved with the Bellman-Ford algorithm.
(e) If Problem III can be solved in polynomial time, then P = NP.', '答案是 (a)(d)。

- (a) 錯：Problem II 是 Hamiltonian path，NP-complete；Floyd-Warshall 求的是最短路徑，不保證每個頂點恰好經過一次。
- (b) 對：對 $K$ 做 binary search（或由大到小試），就能找出最長路徑的長度。
- (c) 對：求出最長路徑長度，和 $K$ 比較即可。
- (d) 錯：權重取負後，無向圖的每條邊都形成負 cycle，最短路徑沒有定義；Bellman-Ford 求的也不是簡單路徑。若這樣可行，就能在多項式時間解 NP-complete 問題。
- (e) 對：Problem III 是 NP-complete。', 'AD', 16, 3);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (17, 9, 16, 'Assume P $\neq$ NP.

For each of the following problems, decide whether it is a P-problem, or an NP-hard (or NP-complete) problem, or neither.

Please answer 1 if it is a P-problem, answer 2 if it is an NP-hard (or NP-complete) problem, and answer 3 if it is neither 1 nor 2.');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a longest simple path between two nodes, where the given graph has positive edge weights.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 2。最長簡單路徑是 NP-hard（包含 Hamiltonian path 作為特例）。', '2', 17, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a shortest simple path between two nodes in a directed graph with negative and/or positive edge weights, and containing negative weight cycles.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 2。有負 cycle 時要求**簡單**路徑，把所有權重取負就變成最長簡單路徑問題，是 NP-hard。（沒有負 cycle 時才能用 Bellman-Ford。）', '2', 17, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a negative weight directed cycle in a weighted directed graph.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 1。Bellman-Ford 做完 $|V| - 1$ 輪後若還能 relax，沿著 predecessor 往回追就能找出負 cycle，$O(VE)$。', '1', 17, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a positive weight directed cycle in a weighted directed graph.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 1。把所有權重取負，正 cycle 就變成負 cycle，用 Bellman-Ford 找，$O(VE)$。', '1', 17, 4);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a largest cycle in a graph, where the edge-weight is 1 for each edge.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 2。最長 cycle 的長度若等於 $|V|$ 就是 Hamiltonian cycle，所以是 NP-hard。', '2', 17, 5);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a smallest cycle in a graph, where the edge-weight is 1 for each edge.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 1。這是求 girth：從每個頂點做 BFS，遇到非 tree edge 就得到一個經過該點的 cycle 長度，取最小值，$O(V(V + E))$。', '1', 17, 6);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a maximum cut in a flow network.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 2。Max-Cut 是 NP-hard（Karp 的 21 個 NP-complete 問題之一）。', '2', 17, 7);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a minimum cut in a flow network.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 1。由 max-flow min-cut theorem，先求最大流，再從 $s$ 在 residual network 中可達的頂點得到最小割，多項式時間（例如 Edmonds-Karp $O(VE^2)$）。', '1', 17, 8);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'Find a maximum independent set in an interval graph.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 1。等同 activity selection：依結束時間排序後 greedy 選最早結束的區間，$O(n \log n)$。（一般圖的 maximum independent set 才是 NP-hard。）', '1', 17, 9);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 16, 'choice', 'The 2-CNF-Satisfiability problem.

(1) P-problem
(2) NP-hard (or NP-complete)
(3) neither', '答案是 1。2-SAT 可以建 implication graph（每個子句 $(a \lor b)$ 對應 $\lnot a \to b$、$\lnot b \to a$），求 SCC，若某個變數 $x$ 和 $\lnot x$ 在同一個 SCC 就無解，線性時間。（3-SAT 才是 NP-complete。）', '1', 17, 10);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 17, 'essay', 'Recall the traveling salesman problem (TSP):

Input: A list of cities; the distances between each pair of cities; a budget $b$.

Output: A route of length less than or equal to $b$ that visits each city exactly once and returns to the origin city, if such a route exists.

The optimization version of this problem asks directly for the shortest route (TSP-OPT):

Input: A list of cities; the distances between each pair of cities.

Output: The shortest possible route that visits each city exactly once and returns to the origin city.

(a) Show that if TSP-OPT can be solved in polynomial time, then so can TSP.

(b) Show that if TSP can be solved in polynomial time, then so can TSP-OPT.', '**(a)** 用 TSP-OPT 求出最短巡迴 $R$，若 $\text{length}(R) \le b$ 就輸出 $R$，否則回答不存在。只多了一次比較，仍是多項式時間。

**(b)** 分兩步：先求最短長度，再找出路徑。

1. **求最短長度**：設距離都是整數，任何巡迴的長度介於 0 和 $D = \sum$ 所有距離之間。對 $b$ 做 binary search，每次呼叫 TSP 判斷「是否存在長度 $\le b$ 的巡迴」，共 $O(\log D)$ 次。$\log D$ 和輸入的位元數同階，所以是多項式次。得到最短長度 $L$。
2. **找出路徑（self-reduction）**：逐一檢查每條邊 $(u, v)$：把它的距離改成非常大（例如 $D + 1$），呼叫 TSP 問「是否仍有長度 $\le L$ 的巡迴」。
   - 有：這條邊不需要，維持改大的距離；
   - 沒有：這條邊必須保留，改回原來的距離。

   最後保留下來的邊就構成一條長度 $L$ 的巡迴。共 $O(n^2)$ 次呼叫。

總共呼叫 TSP 多項式次，每次多項式時間，所以 TSP-OPT 也能在多項式時間內解決。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 18, 'essay', 'For an input connected undirected graph $G$,

- the HP problem asks if $G$ contains a Hamiltonian path; and
- the HC problem asks if $G$ contains a Hamiltonian circuit.

(a) Describe a polynomial-time reduction from HP to HC, and explain why such a reduction works.

(b) Describe a polynomial-time reduction from HC to HP, and explain why such a reduction works.

Remark: No marks may be given if the reduction does not work, or the explanation is incomplete.', '**(a) HP ≤ HC**

給 $G = (V, E)$，加入一個新頂點 $z$，和 $V$ 中**每個**頂點相連，得到 $G''$。只多 $|V|$ 條邊，多項式時間。

- $G$ 有 Hamiltonian path $v_1 \to \cdots \to v_n$：$G''$ 中 $z \to v_1 \to \cdots \to v_n \to z$ 是 Hamiltonian circuit。
- $G''$ 有 Hamiltonian circuit：把 $z$ 從 circuit 中拿掉，剩下的是經過 $V$ 所有頂點各一次的路徑，就是 $G$ 的 Hamiltonian path。

**(b) HC ≤ HP**

任選一個頂點 $v$（$|V| \ge 3$）。在 $G$ 中加入：

- $v''$：$v$ 的複製，和 $v$ 的每個鄰居相連（不和 $v$ 相連）；
- $s$：只和 $v$ 相連；$t$：只和 $v''$ 相連。

得到 $G''$，多項式時間。

- $G$ 有 Hamiltonian circuit $v \to u_1 \to \cdots \to u_k \to v$：$u_k$ 是 $v$ 的鄰居，也就和 $v''$ 相連，所以 $s \to v \to u_1 \to \cdots \to u_k \to v'' \to t$ 是 $G''$ 的 Hamiltonian path。
- $G''$ 有 Hamiltonian path：$s$、$t$ 的 degree 都是 1，只能是路徑的兩個端點，路徑形如 $s \to v \to \cdots \to x \to v'' \to t$。中間經過 $V - \{v\}$ 的所有頂點各一次；$x$ 和 $v''$ 相鄰代表 $x$ 和 $v$ 相鄰，所以 $v \to \cdots \to x \to v$ 是 $G$ 的 Hamiltonian circuit。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 19, 'essay', 'A Hamiltonian path of a graph $G$ is a path that visits each node in $G$ exactly once. Suppose that there is an $O(n^7)$-time algorithm that decides HamP($G$) for any $n$-node graph $G$.

> HamP($G$)
>
> Input: an undirected graph $G$
>
> Output: "Yes", if $G$ has a Hamiltonian path; "No", otherwise.

Give an $O(n^7)$-time algorithm that decides HamEx($G$, $x$) for any $n$-node graph $G$, and prove the correctness of your algorithm. Note that your algorithm must have running time $O(n^7)$. No partial credit will be given if your algorithm runs asymptotically slower.

> HamEx($G$, $x$)
>
> Input: an undirected graph $G$, and a node $x$ in $G$
>
> Output: "Yes", if $G$ has a Hamiltonian path from node $u$ to node $v$ so that $u \neq x$ and $v \neq x$; "No", otherwise.', '**演算法**：若 $n \le 2$，直接回答 No（$x$ 必定是端點）。否則建構 $G''$：

- 加入 $a_1$，和 $G$ 中除了 $x$ 以外的每個頂點相連；加入 $b_1$，只和 $a_1$ 相連。
- 加入 $a_2$，和 $G$ 中除了 $x$ 以外的每個頂點相連；加入 $b_2$，只和 $a_2$ 相連。

回傳 HamP($G''$)。

**時間**：$G''$ 有 $n + 4$ 個頂點，建構 $O(n^2)$，呼叫一次 HamP 為 $O((n+4)^7) = O(n^7)$。

**正確性**：

- ($\Rightarrow$) 若 $G$ 有 Hamiltonian path $u \to \cdots \to v$ 且 $u, v \ne x$，則 $a_1$ 和 $u$ 相連、$a_2$ 和 $v$ 相連，
  $$b_1 \to a_1 \to u \to \cdots \to v \to a_2 \to b_2$$
  是 $G''$ 的 Hamiltonian path。
- ($\Leftarrow$) $b_1$、$b_2$ 的 degree 都是 1，在 Hamiltonian path 中一定是兩個端點，所以路徑形如 $b_1 \to a_1 \to \cdots \to a_2 \to b_2$。$a_1$、$a_2$ 不相鄰，中間的部分是 $G$ 的 Hamiltonian path $u \to \cdots \to v$，其中 $u$ 是 $a_1$ 的鄰居、$v$ 是 $a_2$ 的鄰居，因此 $u \ne x$、$v \ne x$。', NULL);
INSERT INTO question_groups (id, chapter_id, number, content) VALUES (18, 9, 20, 'A Hamiltonian cycle of a graph $G$ is a simple cycle that visits all the nodes in $G$. Suppose that there is an $O(n^7)$-time algorithm that decides HamC($G$) for any $n$-node graph $G$.

> HamC($G$)
>
> Input: a simple undirected graph $G$
>
> Output: "true," if $G$ has a Hamiltonian cycle; "false," otherwise.

Complete Algorithm 5, which is an $O(n^7)$-time algorithm that uses HamC($G$) at most once to decide HamC3($G$, $x$, $y$, $z$) for any $n$-node graph $G$, for some distinct nodes $x, y, z \in G$.

> HamC3($G = (V, E)$, $x$, $y$, $z$)
>
> Input: a simple undirected graph $G = (V, E)$ of $|V| \geq 3$ and three distinct nodes $x, y, z \in G$.
>
> Output: "true," if $G$ has a Hamiltonian cycle $C$ on which $x$, $y$, $z$ are consecutive nodes in an arbitrary order; "false," otherwise.

**Algorithm 5**: HamC3($G = (V, E)$, $x$, $y$, $z$)

```text
1   U ← V ∪ {a, b};
2   F ← E;
3   if at least two of edges (x, y), (y, z), (z, x) are not contained in E then
4       return _____;
5   else if exactly one of edges (x, y), (y, z), (z, x) are not contained in E then
        /* Assume w.l.o.g that (x, y) ∉ E */
6       F ← F ∪ {_____};
7   else
8       F ← F ∪ {_____};
9   end
10  return HamC(H = (U, F));
```');
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 20, 'choice', 'Which of the following shall be replaced in the missing part \_\_\_\_\_ of Line 4?

(a) true
(b) false
(c) HamC($G = (V, E)$)
(d) HamC($H = (U, F)$)
(e) none of the above', '答案是 (b) false。

$x$、$y$、$z$ 在 cycle 上連續出現，代表它們之間至少要有兩條邊（中間那個點連到另外兩個）。三條邊中缺了兩條以上，就不可能連續，直接回傳 false。', 'B', 18, 1);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 20, 'choice', 'Which of the following shall be placed in the missing part \_\_\_\_\_ of Line 6? (Choose all that should be added.)

(a) $(a, x), (b, y)$
(b) $(a, y), (b, z)$
(c) $(a, z), (b, x)$
(d) $(a, b)$
(e) none of the above', '答案是 (b)(c)，也就是加入 $(a, y)$、$(a, z)$、$(b, z)$、$(b, x)$。

$(x, y) \notin E$，三點連續的唯一可能是 $z$ 在中間：$x - z - y$。

新頂點 $a$ 只和 $y$、$z$ 相連，$b$ 只和 $z$、$x$ 相連，degree 都是 2，所以 $H$ 的 Hamiltonian cycle 一定包含 $y - a - z - b - x$ 這一段。

- $G$ 有 cycle $\cdots y - z - x \cdots$：把 $y - z - x$ 換成 $y - a - z - b - x$ 就是 $H$ 的 Hamiltonian cycle。
- $H$ 有 Hamiltonian cycle：其中的 $y - a - z - b - x$ 換回 $y - z - x$（$(y,z)$、$(z,x) \in E$），就是 $G$ 中 $x, z, y$ 連續的 Hamiltonian cycle。', 'BC', 18, 2);
INSERT INTO questions (chapter_id, number, type, content, answer, correct, group_id, position) VALUES (9, 20, 'choice', 'Which of the following shall be placed in the missing part \_\_\_\_\_ of Line 8? (Choose all that should be added.)

(a) $(a, x), (b, y)$
(b) $(a, y), (b, z)$
(c) $(a, z), (b, x)$
(d) $(a, b)$
(e) none of the above', '答案是 (a)(b)(c)，也就是 $a$、$b$ 都和 $x$、$y$、$z$ 三個點相連。

三條邊都存在，任何一個點都可以在中間。$a$、$b$ 只和 $\{x, y, z\}$ 相連，在 $H$ 的 Hamiltonian cycle 中各需要兩個鄰居，共 4 個位置分給 3 個點，所以必有一個點 $m$ 同時和 $a$、$b$ 相鄰，cycle 中出現 $p - a - m - b - q$（$\{p, m, q\} = \{x, y, z\}$；若 $p = q$ 會提早形成只有 4 個點的小 cycle，不可能是 Hamiltonian）。

- $H$ 有 Hamiltonian cycle：把 $p - a - m - b - q$ 換成 $p - m - q$（三條邊都在 $E$ 中），得到 $G$ 中 $x, y, z$ 連續的 Hamiltonian cycle。
- 反過來，$G$ 中的 $p - m - q$ 可以換成 $p - a - m - b - q$。', 'ABC', 18, 3);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 21, 'essay', 'We consider the following problems of undirected graphs.

```graph
caption (a)
node A 1 0
node B 0 1.4
node C 2 1.4
node D 1 2.8
node E 3 2.8
A -- B
A -- C
B -- D
C -- D
C -- E
D -- E
---
caption (b)
node A 1 0
node B 0 1.4
node C 2 1.4
node D 1 2.8
node E 3 2.8
A -- B 4
A -- C 3
B -- D 2
C -- D 6
C -- E 1
D -- E 2
---
caption (c)
node A 1 0
node B 0 1.4
node C 2 1.4
node D 1 2.8
node E 3 2.8
A -- B bold
A -- C bold
B -- C
B -- D
C -- D bold
C -- E bold
D -- E
```

**Hamiltonian cycle problem** is to determine whether a graph has a Hamiltonian cycle. A *Hamiltonian cycle* of a graph is a cycle that goes through every node of the graph exactly once. For example, A-B-D-E-C-A is a Hamiltonian cycle in Figure 1(a).

**Hamiltonian path problem** is to determine whether a graph has a *Hamiltonian path*. A Hamiltonian path from a node $a$ to a node $b$ is a path from $a$ to $b$ that goes through all the other nodes of the graph exactly once. For example, E-D-C-A-B is a Hamiltonian path from E to B in Figure 1(a). We will consider two flavors of the Hamiltonian path problem. For the *given endpoint* Hamiltonian path problem we will be given two nodes $a$ and $b$ and determine if there is a Hamiltonian path between them. For the *any endpoint* Hamiltonian path problem we will determine if there is a Hamiltonian path between any two nodes in the graph.

**Traveling salesman problem** is to determine whether a traveling salesman can go through every city exactly once and return to the starting city, and the total traveling distance is within a given bound, when given the positive integer distance between every two cities. For example, A-B-D-E-C-A is a solution for the graph in Figure 1(b) with a total distance 12.

**Bounded degree spanning tree problem** is to determine if a graph has a *bounded degree spanning tree* of a given degree $D$. A bounded degree spanning tree of degree $D$ is a *spanning tree* in which the degrees of all tree nodes are bounded by $D$. A spanning tree is a tree that spans all nodes, i.e., all nodes are in the tree. For example, the thick edges in Figure 1(c) is a spanning tree of bounded degree 3 because it covers all nodes and the maximum degree among all tree nodes is 3.

Please prove the following three statements. Your proof must be concise and address the key idea only. **Each proof can only use at most *100* Chinese characters or *100* English words. *Oversized proofs will be ignored.***

(a) If the *given endpoint* Hamiltonian path problem is NP-complete, then the Hamiltonian cycle problem is also NP-Complete.

(b) If the Hamiltonian cycle problem is NP-complete, then the traveling salesman problem is also NP-complete.

(c) If the *any endpoint* Hamiltonian path problem is NP-complete, then the bounded degree spanning tree problem is also NP-complete.', '三題的 NP 部分都一樣：給一個 cycle／巡迴／spanning tree，可在多項式時間驗證，所以都屬於 NP。以下只寫 reduction。

**(a)** 給 $(G, a, b)$，加一個新點 $z$ 只連 $a$、$b$。$G$ 有 $a$ 到 $b$ 的 Hamiltonian path，若且唯若新圖有 Hamiltonian cycle（$z$ 的 degree 為 2，cycle 必經 $a - z - b$，拿掉 $z$ 就是那條 path）。

**(b)** 給 $G$，建完全圖：$G$ 中有的邊距離 1、沒有的邊距離 2，上限 $n$。$G$ 有 Hamiltonian cycle，若且唯若有長度 $\le n$ 的巡迴（只能全部走距離 1 的邊）。

**(c)** 令 $D = 2$。最大 degree 為 2 的 spanning tree 就是一條經過所有頂點的路徑，也就是 Hamiltonian path，所以 $G$ 有 Hamiltonian path 若且唯若 $G$ 有 degree-2 的 bounded degree spanning tree。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 22, 'essay', 'The *degree-constrained spanning tree problem* is defined as follows: Given a graph $G = (V, E)$ and a positive integer $k$, does $G$ contain a spanning tree $T$ such that all vertices in $T$ have degree at most $k$? Either give a polynomial time algorithm to solve the degree-constrained spanning tree problem, or prove that this problem is NP-hard.', '這個問題是 **NP-hard**（而且是 NP-complete）。

**Reduction from Hamiltonian path**：給圖 $G$，輸出 $(G, k = 2)$。

- 最大 degree $\le 2$ 的樹沒有分岔，就是一條路徑；它又是 spanning tree，經過所有頂點各一次，所以是 Hamiltonian path。
- 反過來，Hamiltonian path 本身就是一棵每點 degree $\le 2$ 的 spanning tree。

因此 $G$ 有 Hamiltonian path $\iff$ $(G, 2)$ 是 yes 實例。轉換只需 $O(1)$，而 Hamiltonian path 是 NP-complete，所以 degree-constrained spanning tree 是 NP-hard。

另外它屬於 NP：給一棵 spanning tree，檢查它是樹、包含所有頂點、每點 degree $\le k$，都能在多項式時間完成。所以是 NP-complete。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 23, 'essay', 'One of the fundamental concepts in the NP-completeness theory is the polynomial-time problem reduction. How can we show that a problem X can polynomially reduce to another problem Y? It is well known that the problem lower bound of the sorting problem is $\Omega(n \log n)$. Please use the problem reduction concept to prove that the problem lower bound of the Euclidean minimum spanning tree problem is also $\Omega(n \log n)$. Note that the Euclidean minimum spanning tree problem is concerned with finding the minimum spanning tree for $n$ planar points.', '**如何證明 $X \le_p Y$**：給一個多項式時間的轉換 $f$，把 $X$ 的任意實例 $x$ 轉成 $Y$ 的實例 $f(x)$，並且能把 $Y$ 的答案在多項式時間內轉回 $X$ 的答案（判定問題則要證明 $x$ 是 yes $\iff f(x)$ 是 yes）。這樣 $Y$ 的演算法就能用來解 $X$。

**EMST 的下界**：把 sorting reduce 到 EMST。

1. 給 $n$ 個數 $x_1, \ldots, x_n$，轉成平面上的點 $(x_1, 0), \ldots, (x_n, 0)$，$O(n)$。
2. 求這些點的 EMST。所有點都在 $x$ 軸上，MST 一定是把相鄰的點依序連起來的一條路徑（任何跨過中間點的邊都可以換成兩段更短的邊）。
3. 從最小的 $x_i$（$O(n)$ 找到）出發沿著 MST 走，依序輸出就是排序結果，$O(n)$。

如果 EMST 能在 $o(n \log n)$ 時間求出，sorting 也就能在 $o(n \log n) + O(n)$ 時間完成，和 sorting 的下界 $\Omega(n \log n)$ 矛盾。所以 EMST 的下界也是 $\Omega(n \log n)$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 24, 'essay', 'Assume that 3-CNF-SAT problem is already known to be NP-hard, prove that the clique problem is NP-complete.', 'CLIQUE：給圖 $G$ 和整數 $k$，問 $G$ 是否有大小為 $k$ 的 clique。

**1. CLIQUE $\in$ NP**：certificate 是 $k$ 個頂點，檢查它們兩兩相鄰需要 $O(k^2)$。

**2. 3-CNF-SAT $\le_p$ CLIQUE**：給 $\phi = C_1 \land \cdots \land C_k$，每個子句有 3 個 literal。建圖 $G$：

- 每個子句 $C_r$ 的每個 literal $\ell_i^r$ 各對應一個頂點 $v_i^r$，共 $3k$ 個頂點。
- $v_i^r$ 和 $v_j^s$ 之間有邊，若且唯若 $r \ne s$（不同子句），而且 $\ell_i^r$ 和 $\ell_j^s$ 不互為否定（不是 $x$ 和 $\lnot x$）。

令目標大小為 $k$。建圖是 $O(k^2)$。

**正確性**：

- ($\Rightarrow$) 若 $\phi$ 可滿足，每個子句至少有一個 literal 為真，各挑一個，得到 $k$ 個頂點。它們來自不同子句，而且同時為真的 literal 不會互為否定，所以兩兩相鄰，是大小 $k$ 的 clique。
- ($\Leftarrow$) 若 $G$ 有大小 $k$ 的 clique $V''$：同一子句的頂點之間沒有邊，所以 $V''$ 恰好每個子句一個頂點。把這些 literal 設為真；它們兩兩不互為否定，這樣的設定沒有矛盾。每個子句都有一個為真的 literal，$\phi$ 被滿足。

由 1、2，CLIQUE 是 NP-complete。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 25, 'essay', 'Given a graph $G = (V, E)$, a subset of vertices $S \subseteq V$ is said to be a ***k-plex*** if the minimum degree of the subgraph induced by $S$ on $G$ is at least $|S| - k$. For example, $S = \{a, b, c, d, e\}$ is a ***3-plex*** with $|S| = 5$. In contrast, $S^* = \{a, b, c, d, e, f\}$ is not a ***3-plex***.

```graph
node a 1 0
node b 3 0
node f 0 1.2
node c 4 1.2
node e 1 2.4
node d 3 2.4
a -- e
a -- d
b -- e
b -- c
f -- c
c -- d
```

(1) The ***k-plex problem*** is defined as follows: Given a graph $G = (V, E)$, positive integers $k$ and $p$, does $G$ contain a subset of vertices $S$ such that $|S| = p$ and $S$ is a ***k-plex***? Either provide a polynomial time algorithm to solve the k-plex problem or prove that this problem is NP-hard.

(2) Given a ***k-plex*** $S$ and any nonempty subset $S'' \subseteq S$, is $S''$ also a ***k-plex***? If yes, please provide the proof. If no, please provide a counterexample.', '**(1)** k-plex problem 是 **NP-hard**。

當 $k = 1$ 時，1-plex 要求每個頂點在 $S$ 內的 degree $\ge |S| - 1$，也就是和 $S$ 中其他所有頂點都相鄰，正是 **clique**。

Reduction from CLIQUE：給 $(G, p)$，輸出 $(G, k = 1, p)$，$O(1)$ 時間。$G$ 有大小 $p$ 的 clique $\iff$ $G$ 有大小 $p$ 的 1-plex。CLIQUE 是 NP-complete，所以 k-plex 是 NP-hard。（它也屬於 NP：給 $S$ 可在多項式時間檢查，所以是 NP-complete。）

**(2)** **是**，k-plex 的任何非空子集合仍是 k-plex。

$S$ 是 k-plex 代表：每個 $v \in S$ 在 $S$ 中的 degree $\ge |S| - k$，也就是 $v$ 在 $S$ 中**不相鄰**的其他頂點最多

$$(|S| - 1) - (|S| - k) = k - 1 \text{ 個}$$

取 $S'' \subseteq S$，對 $v \in S''$，它在 $S''$ 中不相鄰的頂點是上面那些的子集合，最多仍是 $k - 1$ 個，所以

$$\deg_{S''}(v) \ge (|S''| - 1) - (k - 1) = |S''| - k$$

$S''$ 也是 k-plex。

（題目的例子：$S = \{a,b,c,d,e\}$ 中每個頂點的 degree 都是 $2 = 5 - 3$；加入 $f$ 後 $f$ 只有 1 個鄰居，小於 $6 - 3 = 3$。）', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 26, 'essay', 'The vertex cover problem asks if there exists a set of vertices with size $k$ (called vertex cover) incident to each edge in the graph. Prove the vertex cover problem is NP-complete by reduction from the clique problem.', '**1. VERTEX-COVER $\in$ NP**：certificate 是 $k$ 個頂點，檢查每條邊至少有一端在集合中，$O(E)$。

**2. CLIQUE $\le_p$ VERTEX-COVER**：給 $(G, k)$，$|V| = n$，輸出 $(\bar G, n - k)$，其中 $\bar G$ 是 $G$ 的補圖（$G$ 中沒有的邊在 $\bar G$ 中才有）。建補圖 $O(n^2)$。

**正確性**：$V''$ 是 $G$ 的 clique $\iff$ $V - V''$ 是 $\bar G$ 的 vertex cover。

- ($\Rightarrow$) 設 $V''$ 是 $G$ 的 clique。$\bar G$ 的任一條邊 $(u, v)$ 在 $G$ 中不存在，所以 $u$、$v$ 不可能都在 clique $V''$ 中，至少一個在 $V - V''$。因此 $V - V''$ 蓋住所有邊，大小 $n - k$。
- ($\Leftarrow$) 設 $V - V''$ 是 $\bar G$ 的 vertex cover。若 $u, v \in V''$，$(u, v)$ 不可能是 $\bar G$ 的邊（否則沒被蓋到），所以 $(u, v)$ 是 $G$ 的邊。$V''$ 兩兩相鄰，是 $G$ 中大小 $k$ 的 clique。

CLIQUE 是 NP-complete，由 1、2，VERTEX-COVER 是 NP-complete。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 27, 'essay', 'A vertex cover of a graph $G = (V, E)$ is a subset of vertices $S \subseteq V$ that includes at least one endpoint of every edge in $E$. Use dynamic programming to design a linear time algorithm that outputs the smallest vertex cover in a tree. For example, in the following tree, $\{A, C, D, F\}$ is a vertex cover, and $\{C, E, F\}$ is not a vertex cover. The smallest vertex cover in the following tree is $\{B, E, G\}$.

```graph
node A 2 0
node D 5 0
node B 0.4 1.6
node E 3.4 1.6
node G 6.4 1.4
node C 2 3
node F 5 3
A -- B
A -- E
B -- C
E -- D
E -- F
F -- G
```', '任選一個根（例如 $A$），對每個節點 $v$ 計算兩個值：

- $\text{in}(v)$：$v$ **在** cover 中時，$v$ 的子樹最少需要幾個點；
- $\text{out}(v)$：$v$ **不在** cover 中時，$v$ 的子樹最少需要幾個點。

$$\text{in}(v) = 1 + \sum_{c \in \text{children}(v)} \min(\text{in}(c), \text{out}(c))$$

$$\text{out}(v) = \sum_{c \in \text{children}(v)} \text{in}(c)$$

$v$ 不在 cover 中時，連到子節點的邊必須由子節點負責，所以子節點一定要選。葉子：$\text{in} = 1$、$\text{out} = 0$。答案是 $\min(\text{in}(\text{root}), \text{out}(\text{root}))$，再依每一步選的是哪一個值往下回推，就能輸出集合。

用一次 DFS 依後序計算，每個節點只看自己的子節點，時間 $O(n)$。

**範例**（以 $A$ 為根）：

| 節點 | C | D | G | F | B | E | A |
|---|---|---|---|---|---|---|---|
| in | 1 | 1 | 1 | 1 | 1 | 2 | 4 |
| out | 0 | 0 | 0 | 1 | 1 | 2 | 3 |

最少為 $\min(4, 3) = 3$。$\text{out}(A)$ 代表 $A$ 不選、$B$ 和 $E$ 都要選；$B$ 選了，$C$ 不必選；$E$ 選了，$D$ 不必選；$F$ 的兩個值一樣，取 $\text{out}(F)$，所以 $G$ 要選。得到 $\{B, E, G\}$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 28, 'essay', '3-SAT and SUBSET-SUM are two NP-complete problems. In 3-SAT, we are asked whether a given Boolean formula $\phi$ is satisfiable, where $\phi$ is in 3-conjunctive normal form (3-CNF). In the SUBSET-SUM problem, we are given a finite set of integers, $S$, and a target integer $t$. We ask whether there is a subset $S'' \subseteq S$ whose elements sum to $t$. It has been shown that 3-SAT is polynomial time reducible to SUBSET-SUM. Given the following Boolean formula in 3-CNF,

$$\phi = (x_1 \lor x_2 \lor x_3) \land (x_1 \lor \overline{x_2} \lor x_3) \land (\overline{x_1} \lor \overline{x_2} \lor \overline{x_3})$$

what is its corresponding SUBSET-SUM problem? (You need to show your construction process.)', '用 CLRS 的構造。令 $C_1 = (x_1 \lor x_2 \lor x_3)$、$C_2 = (x_1 \lor \overline{x_2} \lor x_3)$、$C_3 = (\overline{x_1} \lor \overline{x_2} \lor \overline{x_3})$。

每個數寫成 6 位十進位數，前 3 位對應變數 $x_1, x_2, x_3$，後 3 位對應子句 $C_1, C_2, C_3$。

- 每個變數 $x_i$ 產生兩個數 $v_i$（$x_i$ 為真）和 $v_i''$（$x_i$ 為假）：在 $x_i$ 那一位填 1；若 literal $x_i$（或 $\overline{x_i}$）出現在子句 $C_j$，就在 $C_j$ 那一位填 1。
- 每個子句 $C_j$ 產生兩個「補足用」的數 $s_j$、$s_j''$：在 $C_j$ 那一位分別填 1 和 2。
- 目標 $t$：變數位全是 1，子句位全是 4。

| 數 | $x_1$ | $x_2$ | $x_3$ | $C_1$ | $C_2$ | $C_3$ | 值 |
|---|---|---|---|---|---|---|---|
| $v_1$ | 1 | 0 | 0 | 1 | 1 | 0 | 100110 |
| $v_1''$ | 1 | 0 | 0 | 0 | 0 | 1 | 100001 |
| $v_2$ | 0 | 1 | 0 | 1 | 0 | 0 | 010100 |
| $v_2''$ | 0 | 1 | 0 | 0 | 1 | 1 | 010011 |
| $v_3$ | 0 | 0 | 1 | 1 | 1 | 0 | 001110 |
| $v_3''$ | 0 | 0 | 1 | 0 | 0 | 1 | 001001 |
| $s_1$ | 0 | 0 | 0 | 1 | 0 | 0 | 000100 |
| $s_1''$ | 0 | 0 | 0 | 2 | 0 | 0 | 000200 |
| $s_2$ | 0 | 0 | 0 | 0 | 1 | 0 | 000010 |
| $s_2''$ | 0 | 0 | 0 | 0 | 2 | 0 | 000020 |
| $s_3$ | 0 | 0 | 0 | 0 | 0 | 1 | 000001 |
| $s_3''$ | 0 | 0 | 0 | 0 | 0 | 2 | 000002 |
| $t$ | 1 | 1 | 1 | 4 | 4 | 4 | 111444 |

每一位相加最多 $3 + 1 + 2 = 6$，不會進位。

**為什麼對**：變數位要等於 1，所以 $v_i$、$v_i''$ 恰好選一個，對應一組真假值。子句位要等於 4，而 $s_j + s_j''$ 最多補 3，所以每個子句至少要有一個為真的 literal，也就是 $\phi$ 被滿足；反過來，子句中為真的 literal 有 1、2、3 個時，分別用 $s_j + s_j''$、$s_j''$、$s_j$ 補到 4。

**範例**：$x_1 = 1$、$x_2 = 0$、$x_3 = 0$ 滿足 $\phi$。取 $v_1 + v_2'' + v_3'' = 100110 + 010011 + 001001 = 111122$，子句位各差 2，再加 $s_1'' + s_2'' + s_3'' = 000222$，得 $111444 = t$。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 29, 'truefalse', 'True or false. If the statement is false, correct the wrong part.

Finding a longest common subsequence from an arbitrary number of input sequences is a P problem.', '錯。兩個（或固定個數的）序列的 LCS 可以用 DP 在多項式時間解決，但輸入序列的**個數不固定**時，DP 表的大小是 $\prod n_i$，對輸入長度是指數。這個問題是 **NP-hard**（Maier, 1978）。應改為：Finding a longest common subsequence of **two** input sequences is a P problem.', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 30, 'truefalse', 'True or false. If the statement is false, correct the wrong part.

Given a non-negatively weighted graph $G$ and two vertices $u$ and $v$, finding the longest simple path from $u$ to $v$ is a NP-hard problem.', '對。所有權重設為 1、路徑長度問是否 $\ge |V| - 1$，就是問 $u$ 到 $v$ 是否有 Hamiltonian path，而 Hamiltonian path 是 NP-complete，所以最長簡單路徑是 NP-hard。', 'T');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 31, 'essay', 'Given a graph $G = (V, E)$, a vertex cover $C \subseteq V$ is a vertex subset, such that if $(u, v) \in E$, then $u \in C$ or $v \in C$. The minimum vertex cover problem is to find a vertex cover $C^*$ of $G$ with the minimum cardinality. The following algorithm is a $\delta$-approximation algorithm to find a vertex cover $C$ satisfying $|C| \le \delta \cdot |C^*|$. Please compute the minimum value of $\delta$.

```text
Approx_Vertex_Cover(G)
1   C ← ϕ
2   E'' ← E(G)
3   while E'' ≠ ϕ
4       do let (u, v) be an arbitrary edge of E''
5           C ← C ∪ {u, v}
6           remove from E'' every edge incident on either u or v
7   return C
```', '$\delta = 2$。

**$|C| \le 2|C^*|$**：令 $A$ 為第 4 行挑到的邊。每挑一條邊，就刪掉所有和它兩端相鄰的邊，所以 $A$ 中任兩條邊沒有共同端點（是一個 matching）。任何 vertex cover 都必須蓋住 $A$ 的每條邊，而一個頂點最多蓋住 $A$ 中的一條邊，所以 $|C^*| \ge |A|$。演算法每條邊放兩個端點，$|C| = 2|A| \le 2|C^*|$。

**2 是最小的（這個分析是緊的）**：在只有一條邊 $(u, v)$ 的圖上，演算法回傳 $\{u, v\}$，最佳解只要 1 個點；更一般地，在 complete bipartite graph $K_{n,n}$ 上演算法會挑出 $n$ 條邊、回傳全部 $2n$ 個點，最佳解是 $n$。所以 $\delta$ 不能小於 2。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 32, 'essay', 'A *vertex cover* of an undirected graph $G = (V, E)$ is a subset $V'' \subseteq V$ such that if $(u, v)$ is an edge of $G$, then either $u \in V''$ or $v \in V''$ (or both). The *vertex-cover problem* is to find a vertex cover of minimum size in an undirected graph.

```graph
node b 0 0
node c 2 0
node d 4 0
node g 5.6 1.1
node a 0 2
node e 2 2
node f 4 2
b -- c
c -- d
d -- g
b -- a
c -- e
d -- e
d -- f
e -- f
```

(a) What is the optimal vertex cover for the above graph?

(b) Consider the following greedy algorithm: repeatedly select a vertex of highest degree, and remove all of its incident edges. What is the vertex cover for the above graph returned by the algorithm? Does the algorithm have an approximation ratio less than or equal to 2? Give specific reasons for your answer; otherwise, no credit will be given.', '**(a)** 最佳解大小為 **3**，例如 $\{b, d, e\}$：

- $b$ 蓋住 $ab$、$bc$；
- $d$ 蓋住 $cd$、$dg$、$de$、$df$；
- $e$ 蓋住 $ce$、$ef$。

2 個點不夠：$ab$、$ce$、$dg$ 這三條邊兩兩沒有共同端點，至少需要 3 個點。

**(b)** 各點 degree：$d$ = 4，$c$ = $e$ = 3，$b$ = $f$ = 2，$a$ = $g$ = 1。

1. 選 $d$（4），刪除 $cd$、$dg$、$de$、$df$。剩下 $ab$、$bc$、$ce$、$ef$，此時 $b$、$c$、$e$ 的 degree 都是 2。
2. 若選 $b$，刪除 $ab$、$bc$，剩 $ce$、$ef$；再選 $e$。得到 $\{d, b, e\}$，大小 3，剛好是最佳解。
   （若平手時選了 $c$，剩 $ab$、$ef$，還要再選兩個點，得到大小 4 的 cover。）

**近似比不是 2 以內**。這個例子剛好得到最佳解，但一般情況下「每次選 degree 最大的點」只有 $O(\log n)$ 的近似比：存在一類 bipartite graph，一邊是 $k!$ 個點（最佳解），另一邊依序有 $k!/k, k!/(k-1), \ldots, k!/1$ 個點的區塊，greedy 會先選光另一邊的點，得到約 $k! \cdot H_k$ 個，近似比 $H_k = \Theta(\log k)$，可以大於任何常數，當然超過 2。要保證 2 倍要用「挑一條邊、兩端都選」的演算法。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 33, 'essay', 'Let $V$ be a set of $n$ points in the plane. Let $G = (V, E)$ be the complete graph over $V$, and the weight of each edge $e \in E$ is the length of this edge. The Euclidean Traveling Salesman Problem (ETSP) of $V$ is to find the cycle $C^*$ such that $C^*$ visits each node exactly once, and it has the minimum weight among all such cycles. Let $T^*$ be a minimum spanning tree of $G$.

(1) Show that $\omega(T^*) \le \omega(C^*)$, where $\omega(X)$ is the weight of a subgraph $X$ of $G$.

(2) Given $T^*$, design an algorithm to compute a cycle $C$ that is a 2-approximation of the optimal ETSP cycle $C^*$. Namely, $\omega(C^*) \le \omega(C) \le 2\omega(C^*)$. (Hint: first show that $\omega(T^*) \le \omega(C^*) \le 2\omega(T^*)$)', '**(1)** 從 $C^*$ 刪掉任意一條邊，得到一條經過所有點的路徑，它是一棵 spanning tree。邊長都非負，所以

$$\omega(T^*) \le \omega(C^* - e) \le \omega(C^*)$$

**(2)** **MST 加上 preorder walk（捷徑）**：

1. 以任一點為根，對 $T^*$ 做 DFS，依 **preorder**（第一次拜訪的順序）列出所有頂點 $v_1, v_2, \ldots, v_n$。
2. 回傳 cycle $C = v_1 \to v_2 \to \cdots \to v_n \to v_1$。

時間：DFS $O(n)$（不算求 MST）。

**分析**：DFS 的 full walk $W$ 沿著每條樹邊走兩次（下去一次、回來一次），$\omega(W) = 2\omega(T^*)$。$C$ 是把 $W$ 中重複拜訪的點跳過、直接走到下一個新點。歐氏距離滿足三角不等式，跳過中間點不會變長，所以

$$\omega(C) \le \omega(W) = 2\omega(T^*) \le 2\omega(C^*)$$

最後一步用到 (1)。又 $C$ 本身是合法的巡迴，$\omega(C^*) \le \omega(C)$。所以 $C$ 是 2-approximation。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (9, 34, 'essay', 'Given a universal set $U$ and a collection $C = \{C_1, C_2, \ldots, C_n\}$ of subsets of $U$, the set-covering problem is to find a minimum-size subcollection of $C$ that covers all elements of $U$. The SET-COVER-GREEDY algorithm iteratively picks the set that covers the most remaining uncovered elements until all elements are covered.

(a) Complete the following pseudo code by filling $\boxed{6A}$ and $\boxed{6B}$.

```text
Algorithm: SET-COVER-GREEDY(U, C)
1   R ← U
2   C'' ← ∅
3   while R ≠ ∅ do
4       Select a set C_i from C that maximizes [6A]
5       C'' ← C'' ∪ [6B]
6       R ← R − C_i
7   endwhile
8   return C''
```

(b) Give an example for which SET-COVER-GREEDY yields a solution that is double the size of its minimum-size set cover.', '**(a)**

- **6A**：$|C_i \cap R|$（$C_i$ 能蓋住的、還沒被蓋住的元素個數）
- **6B**：$\{C_i\}$

**(b)** 令 $U = \{1, 2, \ldots, 30\}$，

- 最佳解兩個集合：$A = \{1, \ldots, 15\}$、$B = \{16, \ldots, 30\}$；
- 另有 $S_1 = \{1..8\} \cup \{16..23\}$（16 個）、$S_2 = \{9..12\} \cup \{24..27\}$（8 個）、$S_3 = \{13, 14, 28, 29\}$（4 個）、$S_4 = \{15, 30\}$（2 個）。

greedy 的過程：

| 步驟 | $A$ 能新蓋住 | $B$ 能新蓋住 | 最多的集合 | 選擇 |
|---|---|---|---|---|
| 1 | 15 | 15 | $S_1$：16 | $S_1$ |
| 2 | 7 | 7 | $S_2$：8 | $S_2$ |
| 3 | 3 | 3 | $S_3$：4 | $S_3$ |
| 4 | 1 | 1 | $S_4$：2 | $S_4$ |

greedy 選了 4 個集合 $\{S_1, S_2, S_3, S_4\}$，最佳解只要 $\{A, B\}$ 2 個，剛好是兩倍。', NULL);

-- 計算機組織:記憶體階層(Cache)題庫
-- 題目整理自歷屆考古題,不含校名與年份;標準答案與詳解為另外撰寫

INSERT INTO courses (id, slug, name, description, sort_order) VALUES
(2, 'co', '計算機組織', '計算機組織課程考古題,含選擇、是非與問答題。', 2);

INSERT INTO chapters (id, course_id, title, sort_order) VALUES
(3, 2, '記憶體階層(Cache)', 1);

INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 1, 'essay', 'In memory hierarchy, the mapping unit between cache and memory is ________.', '**Block**(又稱 cache line)。

Cache 和 memory 之間以 block 為單位搬移與對應,一次搬整個 block 可以利用 spatial locality。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 2, 'truefalse', 'In order to alleviate the memory wall problem, a small, fast memory called cache memory, which is built with the dynamic random access memory (DRAM) technology, is used in the processor and acts as a DRAM buffer.', '錯。Cache 是用 **SRAM** 做的,速度快但密度低、成本高;DRAM 用在 main memory。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 3, 'choice', 'In the context of memory hierarchy, what are the characteristics of cache memory?

(1) Cache memory has a lower latency than main memory.
(2) Typically uses SRAM (Static RAM) technology.
(3) Larger in size compared to main memory.
(4) Implements temporal and spatial locality principles.
(5) Contains a subset of the data stored in main memory.', '- (1) 對:cache 離 CPU 近、用 SRAM,latency 比 main memory 低。
- (2) 對。
- (3) 錯:cache 比 main memory 小很多。
- (4) 對:cache 的設計就是在利用 temporal 與 spatial locality。
- (5) 對:cache 存的是 main memory 資料的子集合。', '1245');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 4, 'choice', 'Which of the following is wrong?

(1) Cache is usually implemented by SRAM.
(2) Registers are usually allocated by programmers.
(3) Virtual memory is manipulated by OS (Operating System).
(4) Main memory is usually implemented by DRAM.', 'Register 通常是由 **compiler** 做 register allocation,不是由 programmer 配置。其餘敘述都正確。', '2');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 5, 'choice', 'We study the memory hierarchy. Assume that a hierarchical memory contains these hierarchies: magnetic disk, DRAM main memory, and cache memories (1 to 3 levels). Which of the following statements are correct?

(a) Using many hierarchies enlarges the effective memory capacity, while this will slow down the average memory access time.
(b) Cache memory uses the so-called cache block or cache line, which is commonly many bytes in size, to take advantage of program''s spatial locality.
(c) Since the cache miss rate is assumed to be the lower the better, if the electronic technology allows, any cache should be made as large as possible.
(d) Cache memories are usually hardware controlled, and the OS may not even need to know their existence.', '- (a) 錯:memory hierarchy 的目的是讓使用者有最底層的容量,同時有接近最上層的速度,平均存取時間是**變快**,不是變慢。
- (b) 對:一個 block 有多個 bytes,一次搬進來可以利用 spatial locality。
- (c) 錯:cache 越大 hit time 越長、成本和功耗也越高,不是越大越好(L1 尤其要小而快)。
- (d) 對:cache 由硬體管理,對 OS 和程式是透明的。', 'BD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 6, 'choice', 'We continue to look into the memory system design. Now let the hierarchical memory system contains a magnetic disk drive, a DRAM main memory, a cache memory, and a register set in the CPU. Which of the following statements are correct?

(a) All above mentioned memories are random access memories.
(b) If the computer system uses virtual memory system, usually it is the operating system that manages the use of physical memory using the virtual memory manager.
(c) How the registers should be used is totally determined by the C program that is now executing.
(d) For access performance, a cache memory usually decreases its set size when its capacity becomes larger. While the number of pages in a virtual memory space is huge, but the adopted set size is typically the largest possible. The purposes of these two seemingly contradicting schemes are both for the same access performance purpose.', '- (a) 錯:magnetic disk 要移動讀寫頭、等待旋轉,存取時間跟位置有關,不是 random access。
- (b) 對:virtual memory 由 OS 管理(page table、page fault 處理、置換)。
- (c) 錯:register 怎麼用是由 **compiler** 的 register allocation 決定,不是 C 程式本身。
- (d) 錯:兩者目的不同。cache 降低 associativity 是為了縮短 **hit time**;virtual memory 採 fully associative 是因為 page fault 的 miss penalty 極大,要盡量降低 **miss rate**。', 'B');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 7, 'essay', 'Memory system:

1) What is the main objective of the memory hierarchy?
2) What is the fundamental principle that makes the memory hierarchy work? Describe the principle briefly.', '1. **目的**:用多層不同速度、容量、價格的記憶體,讓使用者感覺擁有**最便宜那層的容量**,同時有**接近最快那層的存取速度**。
2. **原理是 principle of locality**:
   - **Temporal locality**:最近存取過的資料,很快會再被存取(例如迴圈變數、迴圈內的指令)。
   - **Spatial locality**:存取某個位址後,附近的位址很快也會被存取(例如循序執行的指令、陣列)。

   因為有 locality,把常用的資料放在上層小而快的記憶體,大部分存取都能在上層完成。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 8, 'choice', 'Programs exhibit the tendency to reference data items that are close to other recently accessed items. We call this as

(1) Temporal locality
(2) Spatial locality
(3) Interleaved executions
(4) Working set model.', '存取**位址相近**的資料是 spatial locality;同一筆資料很快再被存取才是 temporal locality。', '2');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 9, 'choice', 'Which of the following statements are true for memory hierarchy?

(a) Spatial locality refers to the situation that an item tends to be referenced soon once it is referenced
(b) When increasing the size of a cache block, the miss penalty decreases
(c) Increasing cache associativity decreases the utilization of a cache
(d) A valid bit indicates whether the data in a block is valid or not
(e) A cache block is the basic unit for the cache storage', '- (a) 錯:這是 temporal locality 的定義。
- (b) 錯:block 越大,每次 miss 要搬的資料越多,miss penalty **增加**。
- (c) 錯:associativity 越高,block 能放的位置越多,cache 空間的利用率**提高**。
- (d) 對。
- (e) 對:cache 以 block 為單位存放與搬移資料。', 'DE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 10, 'choice', 'Which of the following statements are true regarding memory and cache?

(a) Spatial locality means that if an item is referenced, it will tend to be referenced soon.
(b) Increasing the size of a cache block makes better use of the spatial locality.
(c) If we use the "write through" policy, the dirty bit is needed.
(d) When increasing cache associativity, we increase the utilization of the cache
(e) A direct mapped cache has a lower cache miss rate than a fully associative cache.', '- (a) 錯:這是 temporal locality。
- (b) 對。
- (c) 錯:write-through 每次寫入都會同步寫到 memory,不需要 dirty bit;dirty bit 是 **write-back** 才需要。
- (d) 對。
- (e) 錯:direct mapped 會有 conflict miss,miss rate 通常比 fully associative **高**。', 'BD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 11, 'choice', 'Consider the cache design. Which of the following statements are correct?

(a) Increasing block size can lower compulsory miss as well as miss penalty.
(b) The reason why increasing cache size can lower capacity miss is the available block number in the cache increases.
(c) Increasing block size within reasonable range can raise hit rate.
(d) If memory stores an integer array in a row-based manner, it is more efficient to traverse this array by setting row variable in the outer loop and column variable in the inner loop.', '- (a) 錯:增大 block 可以降低 compulsory miss,但 miss penalty 會**增加**。
- (b) 對:cache 變大,能放的 block 數變多,capacity miss 減少。
- (c) 對:在合理範圍內增大 block,可以多利用 spatial locality,hit rate 上升。
- (d) 對:row-major 存放時,內層迴圈跑 column,存取的位址是連續的,spatial locality 最好。', 'BCD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 12, 'essay', 'In this exercise we look at memory locality properties of matrix computation. The following code is written in C, where elements within the same row are stored contiguously. Assume each word is a 32-bit integer.

```c
for (I=0; I<8; I++)
    for (J=0; J<8000; J++)
        A[I][J] = B[I][0] + A[J][I];
```

1) How many 32-bit integers can be stored in a 16-byte cache block?
2) References to which variables exhibit temporal locality?
3) References to which variables exhibit spatial locality?', '1. 16 bytes / 4 bytes = **4 個** 32-bit integer。
2. **Temporal locality**:`I`、`J`(每次迭代都會用到),以及 `B[I][0]`(內層迴圈 8000 次都讀同一個元素)。
3. **Spatial locality**:`A[I][J]`。內層迴圈 J 遞增時,`A[I][J]` 在同一個 row 中連續存取。

   `A[J][I]` 每次跨一整個 row,位址不連續,沒有 spatial locality。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 13, 'essay', 'Please answer the following questions related to memory locality of matrix multiplication. The following C code having elements within the same row are stored contiguously. The nested loops perform the operations on the floating-point arrays, N and M. Each array element is a 32-bit floating-point number.

```c
for (x = 0; x < 8; x++)
    for (y = 0; y < 8000; y++)
        N[x][y] = M[x][0] + N[x][y];
```

a) Which variables demonstrate temporal locality in their references?
b) Which variables demonstrate spatial locality in their references?
c) If the cache size is unlimited, how many cache blocks, each with 4 words, are required to store all the referenced matrix elements?
d) Assume that the data in the two arrays, N and M, are streaming over Internet (similar to a video streaming application) with predictable data accessing patterns. What technique can be used to bring up adjacent cache blocks into a buffer within the processor core to reduce the data accessing time? Note that when the data is found in the buffer, it is considered as a hit and moved into cache for the next block. Please provide a detailed explanation of how this technique works.', 'a) **Temporal locality**:`x`、`y`,以及 `M[x][0]`(內層 8000 次都讀同一個元素)。`N[x][y]` 在同一次迭代中先讀再寫,也可以算是 temporal locality。

b) **Spatial locality**:`N[x][y]`。內層迴圈 y 遞增,在同一個 row 中連續存取。

c) 一個 block 放 4 個 word:
   - `N`:共存取 8 × 8000 = 64000 個元素,64000 / 4 = 16000 個 block。
   - `M`:只存取 `M[0][0]` 到 `M[7][0]` 這 8 個元素。每個 row 有 8000 個元素,這 8 個元素都在不同的 block,所以要 8 個 block。
   - 合計 **16008 個 block**。

d) **Hardware prefetching**(使用 **stream buffer**):
   - 發生 miss 時,硬體除了把要的 block 搬進 cache,也會把**下一個(或下幾個)相鄰的 block** 預先抓進處理器內的 stream buffer。
   - 之後存取時,如果 cache miss 但資料在 stream buffer 中,就視為 hit,把該 block 搬進 cache,並繼續預抓下一個 block。
   - 資料存取模式可預測(循序串流)時,預抓的 block 幾乎都會被用到,可以把記憶體延遲和計算重疊,降低存取時間。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 14, 'essay', 'Although Amdahl''s Law is a theorem that applies to any system, other important fundamental observations come from properties of programs. The most important program property that we regularly exploit is locality of reference.

1) Explain the temporal and spatial localities.
2) Consider the following code. Give one example of the temporal locality and one example of the spatial locality in the code.

```c
for (i = 0; i < 10; i++)
    for (i = 0; i < 20; i++)
        A[i] = A[i] + i
```', '1. - **Temporal locality**:最近存取過的資料或指令,很快會再被存取。
   - **Spatial locality**:存取某個位址後,附近的位址很快也會被存取。
2. (原題兩層迴圈都寫成 `i`,應是 `i`、`j` 的筆誤,不影響作答)
   - **Temporal locality**:迴圈變數 `i` 每次迭代都被讀寫;迴圈本體的指令反覆執行;`A[i]` 在同一次迭代中先讀後寫。
   - **Spatial locality**:`A[0]`、`A[1]`、`A[2]`… 依序存取相鄰位址;迴圈內的指令也是連續存放、循序執行。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 15, 'essay', 'Program A consists of 2000 consecutive add instructions, while program B consists of a loop that executes a single add instruction 2000 times. You run both programs on a certain machine and find that program B consistently executes faster. Explain.', '關鍵在 **instruction cache** 與 **temporal locality**:

- Program B 的迴圈只有少數幾條指令,第一次載入 instruction cache 後,之後 2000 次都會 hit。
- Program A 有 2000 條不同的指令,每條只執行一次,沒有 temporal locality。雖然循序執行有 spatial locality,但每跨到新的 block 都會發生 compulsory miss,需要從 memory 取指令。

所以 A 有大量 instruction cache miss,B 幾乎全部 hit,B 執行得比較快。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 16, 'choice', 'Regarding the cache design, what is the following description true?

(a) With the criteria of the identical entries, we need more tag bits in a multi-word cache than in set-associative cache.
(b) Through interchanging the loops in a code, the cache miss rate cannot be degraded.
(c) Through the way prediction technique, the miss penalty during the cache access can be reduced.
(d) If we pipeline the cache access, the cache bandwidth can be improved.', '- (a) 錯:entry 數相同時,set-associative cache 的 set 數較少、index bits 較少,tag bits 反而**比較多**;multi-word block 只是多了 offset bits,tag 不會比較多。
- (b) 錯:loop interchange 正是用來改善存取順序、**降低** miss rate 的 compiler 技巧。
- (c) 錯:way prediction 降低的是 **hit time**,不是 miss penalty。
- (d) 對:pipelined cache access 讓每個 cycle 都能開始一次存取,提高 bandwidth(但 hit 的 latency 會變長)。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 17, 'choice', 'Which one of the following statements is not correct?

(a) Induction-variable access is an example of temporal locality.
(b) Array access is an example of spatial locality.
(c) For a fixed-size cache, initially larger block can reduce miss rate due to spatial locality; however, as block size increases to a certain level, miss rate may increase.
(d) For cache access scheme, write-through scheme has to write data to memory and data consistency is realize, but CPU has to wait.
(e) Write buffer scheme is similar to write-through except that write buffer scheme writes data to buffers rather than to memory. CPU also needs to wait for the completion of buffer writing but does not need to wait too long since buffer writing is much faster than memory writing.', '(e) 錯在「CPU 需要等 buffer 寫完」。使用 write buffer 時,CPU 把資料寫進 cache 和 write buffer 後就**繼續執行**,由 write buffer 在背景寫回 memory;只有 write buffer 滿了才需要 stall。

其餘敘述都正確:(a) 迴圈的 induction variable 反覆存取,是 temporal locality;(b) 陣列連續存取,是 spatial locality;(c) block 過大時 block 數變少,miss rate 反而上升;(d) 沒有 write buffer 的 write-through 每次寫入都要等 memory。', 'E');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 18, 'choice', 'A data cache usually has multiple cache blocks. The set-associative cache includes tag, index, and offset fields to manage each cache block. What are impacts when increasing the size of cache blocks in a data cache?

(a) The large cache block facilitates the usage of temporal locality on the data cache
(b) Large cache miss penalty
(c) Reducing the tag overhead
(d) Decreasing the cache miss rate', '- (a) 錯:大 block 利用的是 **spatial** locality。cache 容量固定時 block 數變少,對 temporal locality 反而不利。
- (b) 對:每次 miss 要搬更多資料。
- (c) 對:容量固定時 block 數變少,需要的 tag 數量變少,tag 佔的空間比例降低。
- (d) 對:在合理範圍內增大 block,compulsory miss 減少,miss rate 下降(block 過大才會反升)。', 'BCD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 19, 'choice', 'Which ones of the following statements are correct?

(a) Consider the code sequence `{k = 10; while (k >= 1) {Dat[k] = Dat[k] + 2; k--;}};` spatial locality occurs on accessing variable k.
(b) Consider the above code sequence; spatial locality occurs on accessing array Dat.
(c) Assume a compiler does not have any optimization technique; Consider two sequential code sequences: **Code 1:** `for (i = 0; i < maxX; i++) for (i = 0; i < maxY; i++) Dat[i][i]++;` **Code 2:** `for (i = 0; i < maxY; i++) for (i = 0; i < maxX; i++) Dat[i][i]++;` The performances of two sequential codes are the same since modern cache design has very high cache hit rate (almost near 100%) and thus memory access time can be reduced significantly.', '- (a) 錯:`k` 是同一個變數反覆存取,屬於 **temporal** locality。
- (b) 對:`Dat[10]`、`Dat[9]`… 依序存取相鄰位址(往下走也算)。
- (c) 錯:(原題迴圈變數應為 `i`、`j`,是筆誤)兩段程式的存取順序不同,一個沿 row 連續存取,一個跨 row 跳著存取,spatial locality 不同,cache miss 數差很多,效能不會相同。', 'B');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 20, 'essay', 'What are three types of cache misses?', '3C:

1. **Compulsory miss**(cold-start miss):第一次存取某個 block,cache 裡一定沒有。
2. **Capacity miss**:cache 容量不足以放下程式需要的所有 block,block 被替換後再次存取而 miss。
3. **Conflict miss**(collision miss):在 direct mapped 或 set-associative cache 中,多個 block 對應到同一個 set 而互相替換所造成的 miss;fully associative 不會有。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 21, 'essay', 'Answer the following questions:

a) What is the 3Cs model for cache misses?
b) What design changes can be used to improve any one of the 3Cs?
c) What possible negative effect may occur for each of the design changes?', 'a) 3C 把 miss 分成三類:
   - **Compulsory**:第一次存取某個 block。
   - **Capacity**:cache 放不下所有需要的 block。
   - **Conflict**:多個 block 對應到同一個 set 而互相替換。

b) / c) 改善方式與副作用:

- **Compulsory → 增大 block size**:副作用是 miss penalty 增加;block 太大時 block 數變少,反而增加 conflict / capacity miss。
- **Capacity → 增大 cache size**:副作用是 hit time 變長,成本與功耗增加。
- **Conflict → 提高 associativity**:副作用是 hit time 變長(要比較更多 tag、多工器變大),硬體成本增加。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 22, 'choice', 'Which of the following statements are correct?

(a) It is possible that increasing block size could increase the overall miss rate.
(b) It is possible to decrease the occurrence of capacity misses by increasing block size.
(c) It is possible to decrease the occurrence of conflict misses by increasing associativity.
(d) It is possible to "eliminate" the occurrence of conflict misses by further increasing associativity.
(e) It is possible that increasing associativity could increase the overall miss rate.', '- (a) 對:cache 容量固定時 block 太大,block 數變少,miss rate 會上升。
- (b) 錯:block size 影響的是 compulsory miss。容量固定時加大 block 會讓 block 數變少,capacity miss 不會因此減少。
- (c) 對。
- (d) 對:提高到 fully associative 時,依定義就沒有 conflict miss。
- (e) 對:實際上可能發生。例如在特定存取模式下,LRU 替換在高 associativity 時反而做出較差的選擇,miss rate 略升。', 'ACDE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 23, 'choice', 'Which of the following can reduce Cold (or Compulsory) misses?

(a) Larger cache line size
(b) Sequential cache prefetching
(c) Higher associativity
(d) LRU replacement algorithm', '- (a) 對:一次搬進更多相鄰資料,之後存取附近位址就不必再 miss。
- (b) 對:在真正存取前就把下一個 block 預先抓進來。
- (c) 錯:associativity 降低的是 conflict miss。
- (d) 錯:替換策略影響的是 conflict / capacity miss,第一次存取還是一定會 miss。', 'AB');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 24, 'essay', 'Please fill "?" with the answer of "up" or "down" in the following. For example, when associativity goes up, the access time goes up.

- Associativity (up):Effect on miss rate:conflict miss **?**;Possible effects:access time **up**
- Cache size (down):Effect on miss rate:capacity miss **?**;Possible effects:access time **?**
- Block size (down):Effect on miss rate:spatial locality **?**;Possible effects:miss penalty **?**', '- Associativity (up):conflict miss **down**;access time up
- Cache size (down):capacity miss **up**;access time **down**
- Block size (down):spatial locality **down**(能利用的 spatial locality 變少);miss penalty **down**(每次 miss 搬的資料變少)', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 25, 'essay', 'The following table summarizes the memory hierarchy parameters and their effects on performance. Fill in the potential advantages and possible disadvantages of each design change with the most proper statement from below.

Design changes:

- Increase cache size
- Increase block size
- Increase associativity
- More sophisticated replacement policy

Statements:

(a) Decrease capacity misses
(b) Decrease conflict misses
(c) Decrease compulsory misses
(d) Decrease access time
(e) Decrease decision time
(f) Decrease miss penalty
(g) Increase capacity misses
(h) Increase conflict misses
(i) Increase compulsory misses
(j) Increase access time
(k) Increase decision time
(l) Increase miss penalty', '- **Increase cache size**:優點 (a) Decrease capacity misses;缺點 (j) Increase access time
- **Increase block size**:優點 (c) Decrease compulsory misses;缺點 (l) Increase miss penalty(block 太大時也可能 (h) 增加 conflict misses)
- **Increase associativity**:優點 (b) Decrease conflict misses;缺點 (j) Increase access time
- **More sophisticated replacement policy**:優點 (b) Decrease conflict misses(選對要替換的 block,降低 miss rate);缺點 (k) Increase decision time(決定替換哪個 block 的邏輯較複雜)', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 26, 'choice', 'Regarding the cache miss, what is the following description true?

(a) Compulsory miss indicates that the cache cannot contain all blocks required for the execution.
(b) Coherence miss only happens in multi-core systems.
(c) The miss rate will go down while the block size is made very large.
(d) Increasing the associativity decreases miss rate due to lower compulsory miss.', '- (a) 錯:這是 capacity miss 的定義。
- (b) 對:coherence miss 是其他處理器寫入使本地 block 被 invalidate 所造成,只會出現在多處理器(多核心)系統。
- (c) 錯:block 太大時 block 數過少,miss rate 反而上升。
- (d) 錯:提高 associativity 降低的是 **conflict** miss。', 'B');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 27, 'choice', 'About cache optimization, which of the following statements is/are correct?

(a) Larger block sizes reduce compulsory misses, increase the miss penalty, and can increase capacity or conflict misses.
(b) Larger cache capacities reduces miss rate but may incur longer hit time and higher cost and power.
(c) Greater associativity reduces conflict misses. Greater associativity can come at the cost of increased hit time.', '三個敘述都正確,分別是三種基本 cache 最佳化的優點與代價:

- (a) 大 block:降低 compulsory miss;代價是 miss penalty 增加,block 數變少也可能增加 capacity / conflict miss。
- (b) 大 cache:降低 capacity miss;代價是 hit time、成本、功耗增加。
- (c) 高 associativity:降低 conflict miss;代價是 hit time 增加。', 'ABC');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 28, 'choice', 'What factors influence the effectiveness of a cache memory in a memory hierarchy? (Select all that apply)

(1) Cache size
(2) Associativity
(3) Cache line size
(4) Clock frequency of the CPU
(5) All of the above', 'Cache 的效果(hit rate)取決於 cache 本身的組態:**cache size**、**associativity**、**line size**。CPU 的時脈頻率不會改變 cache 的 hit / miss 行為,所以 (4) 不選,(5) 也不成立。', '123');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 29, 'choice', 'Which of the following statements are true?

(1) Increasing associativity of a cache would usually reduce the miss rate and the hit time.
(2) The branch offset field in the MIPS instruction is specified as a multiple of 4, i.e. a branch offset of 1 means 4 bytes. This enables a much larger range of branch offsets than if the offset were specified in bytes.
(3) We can always increase the hit rate by increasing the size of a cache.
(4) Pipeline registers between stages are necessary when performing pipelining.
(5) MIPS instructions are 32 bits.', '- (1) 錯:提高 associativity 通常降低 miss rate,但 hit time 會**增加**。
- (2) 對:指令都對齊 4 bytes,offset 以 word 為單位,範圍可擴大 4 倍。
- (3) 錯:不是「always」。例如 compulsory miss 不會因為 cache 變大而減少,存取模式本身也可能使 hit rate 不再提升。
- (4) 對:pipeline register 用來保存各 stage 之間的資料與控制訊號。
- (5) 對:MIPS 指令固定 32 bits。', '245');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 30, 'choice', 'Please answer which of the following are correct statements.

(a) L1 cache is closer to CPU than L2 cache.
(b) Compilers use the total cache size to tune the machine code performance.', '- (a) 對。
- (b) 對:compiler 做 blocking(tiling)等最佳化時,會依 cache 容量決定區塊大小,讓工作集放得進 cache。', 'AB');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 31, 'choice', 'Please answer which of the following are correct statements.

(a) Compilers use the cache line size to tune the machine code performance.
(b) Compilers use cache hit ratio to tune machine code performance.
(c) Compilers use cache total store order to tune machine code performance.', '- (a) 對:compiler 會依 line size 做資料對齊、padding、prefetch 距離等最佳化。
- (b) 錯:hit ratio 是程式執行時才知道的結果,不是 compiler 編譯時能拿來調整的硬體參數。
- (c) 錯:total store order(TSO)是 memory consistency model,跟 cache 的效能調校無關。', 'A');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 32, 'essay', 'Describe two replacing schemes used in set-associative cache.', '1. **LRU(Least Recently Used)**:替換掉 set 中最久沒有被存取的 block。利用 temporal locality,效果好,但 associativity 越高,記錄使用順序的硬體越複雜。
2. **Random**:從 set 中隨機挑一個 block 替換。硬體簡單,在高 associativity 時效果與 LRU 接近。

(也可以回答 **FIFO**:替換最早放進 set 的 block。)', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 33, 'essay', '在記憶體階層架構中，有兩種基本的寫入機制：write-through 與 write-back，請解釋說明這兩種機制。當要對於同一區塊中的多個各別字組做寫入動作時，哪種機制較佳，請說明原因。', '- **Write-through**:每次寫入時,同時更新 cache 和下一層記憶體,兩者資料一致。缺點是每次寫入都要寫 memory,通常要搭配 write buffer 才不會拖慢 CPU。
- **Write-back**:寫入時只更新 cache,並把 block 標成 dirty;等這個 block 被替換時,才把整個 block 寫回下一層。

**對同一 block 中多個 word 寫入時,write-back 較佳**。這些寫入都只發生在 cache 裡,block 被替換時只需寫回一次;write-through 則每個 word 都要寫一次 memory,佔用大量 memory bandwidth。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 34, 'choice', 'Which statement is not the key feature of write-back used in the cache?

(a) Individual words can be written by the processor at the rate that the cache, rather than the memory, can accept them.
(b) Multiple writes within a block require only one write to the lower level in the hierarchy.
(c) When blocks are written back, the system can make effective use of a high-bandwidth transfer, since the entire block is written.
(d) When blocks are written back, the write allocate policy is usually used to improve the write performance.', '(a)(b)(c) 是課本列出的 write-back 優點。

(d) 不是 write-back 的特性:write allocate 是處理 **write miss** 的策略(miss 時先把 block 搬進 cache),跟 block 寫回下一層無關。雖然 write-back 通常搭配 write allocate,但這不是「寫回 block 時」的特性。', 'D');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 35, 'choice', 'Which of the following statement about Cache is/are TRUE?

(1) In a write-through cache policy, data is written to both the cache and the main memory on every write operation.
(2) Write-back caching can lead to a higher bus and memory bandwidth usage compared to write-through caching.
(3) Write-back caching is generally more suitable for systems where write operations are frequent.
(4) Write-back caching is more likely to experience consistency issues in a multi-processor environment.', '- (1) 對。
- (2) 錯:write-back 只在替換 dirty block 時才寫回,bus / memory bandwidth 用量比 write-through **低**。
- (3) 對:寫入頻繁時,write-back 可以把多次寫入合併成一次寫回。
- (4) 對:write-back 時 memory 中的資料可能是舊的,多處理器之間較容易出現不一致,需要 coherence protocol 處理。', '134');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 36, 'choice', 'Which of the following is (are) true about data cache?

(a) When a data cache write miss occurs, the cache controller first fetches the missing block into the cache and then the data are written into the cache. This is the write-allocate policy.
(b) When a data cache write hit occurs, the data are only written into the cache. This is the write-back policy.
(c) Data cache is typically deployed at the fetch stage of a pipelined processor.
(d) A L1 data cache is typically unified with the L1 instruction cache to reduce cache size.
(e) A write buffer is typically deployed with the data cache to improve performance.', '- (a) 對。
- (b) 對。
- (c) 錯:data cache 在 **MEM** stage 存取;IF stage 存取的是 instruction cache。
- (d) 錯:L1 通常把 instruction cache 和 data cache **分開**(split),讓取指令和存取資料可以同時進行。
- (e) 對:write buffer 讓 CPU 不必等寫入 memory 完成。', 'ABE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 37, 'choice', 'Followings are statements about handling writes. Which statement is wrong?

(1) Write through scheme always updates both the cache and the next lower level of the memory hierarchy.
(2) Write back scheme updates values only to the block in the cache, then writing the modified block to the lower level of the hierarchy when the block is replaced.
(3) Write through scheme ensures that data is always consistent between the cache and memory.
(4) Write back scheme can use a write buffer to improve the performance. A write buffer stores the data while it is waiting to be written to memory. After writing the data into the cache and into the write buffer, the processor can continue execution.', '(4) 描述的是 **write-through** 搭配 write buffer 的做法:每次寫入都把資料放進 write buffer,CPU 再繼續執行。write-back 寫入時只寫 cache,不會每次都寫進 write buffer,所以這段敘述放在 write-back 上是錯的。', '4');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 38, 'essay', 'A new processor can use either a write-through or write-back cache selectable through software.

a) Assume the processor will run data intensive applications with a large number of load and store operations. Explain which cache write policy should be used.
b) Consider the same question but this time for a safety critical system in which data integrity is more important.', 'a) 選 **write-back**。大量 store 時,write-through 每次寫入都要寫 memory,會塞滿 bus 和 write buffer 而造成 stall;write-back 把同一 block 的多次寫入合併,替換時才寫回一次,效能較好。

b) 選 **write-through**。memory 中隨時保有最新資料,cache 出錯或系統當機時資料不會遺失;write-back 的 dirty block 在寫回前只存在 cache,資料完整性較難保證。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 39, 'choice', 'Which of the following statements are NOT true?

(a) For a cache with write back strategy, read misses might result in writes.
(b) For a cache with write through strategy, a write buffer is not necessary.
(c) Write after write (WAW) hazards can be resolved by register renaming.
(d) Read after write (RAW) hazards can be resolved by register renaming.
(e) Distributed shared-memory scheme will not result in non-uniform memory access time for multiprocessor machines.', '- (a) 正確:read miss 要替換的 block 若是 dirty,就要先寫回 memory。
- (b) **不正確**:write-through 每次寫入都要寫 memory,沒有 write buffer 時 CPU 每次都要等,效能很差,所以實務上必須搭配 write buffer。
- (c) 正確:WAW 是 name dependence,可用 register renaming 消除。
- (d) **不正確**:RAW 是真正的資料相依(true dependence),renaming 無法消除,只能用 forwarding 或 stall 處理。
- (e) **不正確**:distributed shared memory 中,存取本地記憶體和遠端記憶體的時間不同,正是 **NUMA**。', 'BDE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 40, 'choice', 'About memory hierarchy, which of the followings are true?

(a) For virtual memory, usually write-through strategy is used to update the lower level storage.
(b) Implementing higher associativity in cache can reduce conflict miss.
(c) For virtual memory, usually fully associative placement strategy is used.
(d) If the page size is larger, the size of the page table is also larger.
(e) If write-back strategy is used, it is possible that read misses would produce writes.', '- (a) 錯:寫入 disk 太慢,virtual memory 一律用 **write-back**(dirty bit)。
- (b) 對。
- (c) 對:page fault 的代價極大,page 可以放在任何 frame(fully associative),盡量降低 miss rate。
- (d) 錯:page 越大,page 數越少,page table entry 越少,page table **越小**。
- (e) 對:read miss 替換到 dirty block 時要先寫回。', 'BCE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 41, 'choice', 'Which of the following is (are) true about cache operations?

(a) A processor writes data into a cache line, which is also updated in other processor''s cache. This is the write-through policy.
(b) When a data cache write hit occurs, the written data are also updated in the next level of memory. This is the write-back policy.
(c) When a data cache write miss occurs, the cache controller first fetches the missing block into cache and then the data are written into the cache. This is the write-allocate policy.
(d) When a data cache write hit occurs, the data are only written into the cache. This is the write-back policy.', '- (a) 錯:更新其他處理器 cache 中的副本是 coherence protocol 的 **write-update**(write-broadcast),不是 write-through。
- (b) 錯:同時更新下一層是 **write-through**。
- (c) 對。
- (d) 對。', 'CD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 42, 'choice', 'Which of the following is (are) true about cache operations?

(a) When a data cache write hit occurs, the written data are also updated in the next level of memory. This is the write-through policy.
(b) When a data cache write miss occurs, the cache controller first fetches the missing block into cache and then the data are written into the cache. This is the write-allocate policy.
(c) When a data cache write miss occurs, the cache controller first fetches the missing block into cache and then the data are written into the cache. This is the write-around policy.
(d) When a data cache write hit occurs, the data are only written into the cache. This is the write-back policy.
(e) A processor writes data into a cache line which is also present in other processor''s cache. This is the write-allocate policy.', '- (a) 對。
- (b) 對。
- (c) 錯:write-around(no-write-allocate)是 write miss 時**不**把 block 搬進 cache,直接寫到下一層。
- (d) 對。
- (e) 錯:這是多處理器 coherence 的情境(write-invalidate / write-update),跟 write-allocate 無關。', 'ABD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 43, 'choice', 'Which of the following is (are) true?

(a) When a cache write miss occurs, the written data are only updated in the main memory. This is the write-around policy.
(b) There is no cache coherency problem for the write-through cache since the data are written into the next level of memory.
(c) When a cache write hit occurs, the written data are only updated in the cache. This is the write-back policy.
(d) Cache data inconsistency appears in a write-back cache when an I/O master writes data into the memory block which is cached.', '- (a) 對:write-around(no-write-allocate)。
- (b) 錯:write-through 只保證 cache 和 memory 一致。多處理器時,其他處理器的 cache 仍可能留著舊資料;I/O 直接寫 memory 時,cache 也會變成舊的,一樣有 coherency 問題。
- (c) 對。
- (d) 對:I/O(DMA)直接寫 memory,cache 中的副本就變成舊資料。', 'ACD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 44, 'essay', 'Assume a memory system has the following characteristics:

1) The CPU sends references to cache at the rate of 10^8 words per second.
2) 70% of those references are reads.
3) The memory system supports 10^8 words per second, reads or writes.
4) The bus reads or writes a single word at a time.
5) The hit rate for the memory accesses is 90%.
6) A two-word cache block is read in upon any read miss.
7) 20% of blocks in the cache have been modified at any given time.
8) The cache uses no-write allocate on a write miss.

Calculate the percentage of memory bandwidth used on the average in the following two cases:

a) The cache is write through.
b) The cache is write back.', 'CPU 每秒送出的 reference 數與 memory 每秒能處理的 word 數相同(都是 10^8),所以「每個 reference 平均要傳幾個 word」就是 memory bandwidth 的使用比例。

**a) Write-through**

- Read miss:0.7 × 0.1 × 2 words = 0.14
- 所有寫入都直接寫到 memory:0.3 × 1 word = 0.30
- 合計 0.44 → 使用 **44%** 的 memory bandwidth

**b) Write-back**

- Read miss 讀入 block:0.7 × 0.1 × 2 = 0.14
- Read miss 替換到 dirty block 要先寫回:0.7 × 0.1 × 0.2 × 2 = 0.028
- Write miss(no-write allocate,直接寫 memory):0.3 × 0.1 × 1 = 0.03
- Write hit 只寫 cache,不用傳到 memory
- 合計 0.198 → 使用約 **19.8%** 的 memory bandwidth', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 45, 'essay', '1) Describe at least one clear advantage a Harvard architecture (separate instruction and data caches) has over a unified cache architecture (a single cache memory array accessed by a processor to retrieve both instruction and data).

2) Describe one clear advantage a unified cache architecture has over the Harvard architecture.', '1. **Harvard(split cache)的優點**:取指令(IF)和存取資料(MEM)可以在同一個 cycle 同時進行,bandwidth 加倍,避免 pipeline 的 **structural hazard**。另外兩個 cache 可以各自調整大小、block size、associativity。
2. **Unified cache 的優點**:容量由指令和資料**動態共用**,哪一邊需要較多空間就自動多用,總容量相同時整體 **miss rate 較低**;也只需要一套硬體。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 46, 'choice', 'Using separated instruction cache and data cache instead of a unified cache could mainly reduce which kind of hazard?

(a) Control hazard
(b) Structural hazard
(c) Data hazard
(d) None of above', 'Unified cache 只有一個存取埠時,IF 取指令和 MEM 存取資料會在同一個 cycle 搶用 cache,這是 **structural hazard**。分成 I-cache 和 D-cache 就可以同時存取。', 'B');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 47, 'choice', 'Which of the following statements are true regarding Instruction cache (I-cache) and Data cache (D-cache) in L1 cache?

(1) Compared with the original I-cache miss rate, the L1 cache miss rate will increase when I-cache and D-cache are merged.
(2) The L1 cache miss rate will decrease when I-cache and D-cache are merged, compared with the original D-cache miss rate.
(3) We can use different path to access instruction and data at the same time,
(4) Using separated I-cache and D-cache instead of a unified cache can reduce structural hazard.
(5) None of the above.', '- (1) 對:I-cache 的 miss rate 本來就很低(指令 locality 好),合併後的整體 miss rate 介於兩者之間,比原本 I-cache 高。
- (2) 對:D-cache 的 miss rate 較高,合併後資料可以用到更多空間,整體 miss rate 比原本 D-cache 低。
- (3) 對:split cache 有各自的存取路徑,可以同時取指令和資料。
- (4) 對。', '1234');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 48, 'choice', 'Which of the following is (are) true?

(a) A non-blocking cache allows hit under miss to hide miss latency.
(b) A non-blocking cache does not allow miss under hit to hide miss latency.
(c) Miss under miss allows multiple outstanding cache misses.
(d) A non-blocking cache allows a load instruction to access the cache if the previous load is a cache miss.', '- (a) 對:處理 miss 的期間,後續的存取如果 hit 可以繼續被服務。
- (b) 錯:non-blocking cache 的重點就是 miss 時不會擋住其他存取。
- (c) 對:miss under miss 允許同時有多個尚未完成的 miss。
- (d) 對:前一個 load miss 時,後面的 load 仍可存取 cache。', 'ACD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 49, 'choice', 'A cache that has a fixed number of locations (at least two) where each block can be placed. We call this as

(1) Fully associative cache
(2) Direct mapped cache
(3) Set-associative cache
(4) Multi-level cache', 'Set-associative cache 中,每個 block 對應到一個固定的 set,可以放在該 set 的 n 個位置之一(n ≥ 2)。Direct mapped 只有一個位置,fully associative 則是任何位置都可以。', '3');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 50, 'choice', 'In a cache memory system, what are the characteristics of direct-mapped, set-associative, and fully-associative caches? (Select all that apply)

(1) Direct-mapped caches have one set.
(2) Set-associative caches allow a block of memory to be placed in any cache line within a specific set.
(3) Fully-associative caches provide a unique cache line for every block of memory.
(4) Direct-mapped caches have lower hit rates compared to set-associative and fully-associative caches.
(5) All of the above', '- (1) 錯:direct-mapped 是**每個 set 只有一個 block**,set 數等於 block 數。只有一個 set 的是 fully associative。
- (2) 對。
- (3) 錯:fully associative 的 block 可以放在**任何** cache line;每個 block 只有唯一位置的是 direct-mapped。
- (4) 對:direct-mapped 有較多 conflict miss,一般來說 hit rate 較低。', '24');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 51, 'essay', '1) Briefly describe the three common strategies for each block placement.

2) Compare the strategies mentioned in (1) in terms of the cache miss rate and the hardware implementation cost.', '1. 三種 block placement:
   - **Direct mapped**:每個 block 只能放在一個固定位置,位置 = (block address) mod (block 數)。
   - **Set associative(n-way)**:每個 block 對應到一個固定的 set,可以放在該 set 的 n 個位置之一,set = (block address) mod (set 數)。
   - **Fully associative**:block 可以放在 cache 的任何位置。
2. 比較:
   - **Miss rate**:fully associative < set associative < direct mapped(associativity 越高,conflict miss 越少)。
   - **硬體成本**:direct mapped < set associative < fully associative。associativity 越高,需要的 comparator 越多(fully associative 每個 entry 都要一個)、tag bits 越多、多工器越大,hit time 也越長。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 52, 'choice', 'Virtual memory is a technique that uses main memory as a "cache" for secondary storage. Which of the following statement about cache is/are TRUE?

(1) Write-back cache writes data to the main memory immediately after each write operation, ensuring that the cache and main memory are always in sync.
(2) A direct-mapped cache allows multiple cache lines to map to the same set, reducing the likelihood of cache conflicts and improving overall cache performance.
(3) In a fully-associative cache, each memory block can be placed in any cache line, minimizing the need for replacement policies and making cache management simpler.
(4) Least Recently Used (LRU) is a cache replacement policy that evicts the cache line containing the data that has not been accessed for the longest period.', '- (1) 錯:這是 write-through 的描述。
- (2) 錯:direct-mapped 每個 set 只有一條 line,多個 memory block 搶同一條 line,conflict 反而最多。
- (3) 錯:fully associative 的每個 block 都可能被替換,**最需要**替換策略,管理也最複雜。
- (4) 對。', '4');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 53, 'choice', 'Increasing the degree of associativity of a cache scheme will

(a) Increase the miss rate.
(b) Increase the hit time.
(c) Increase the number of comparators.
(d) Increase the number of tag bits.
(e) Increase the complexity of LRU implementation.', '- (a) 錯:通常會**降低** miss rate(conflict miss 減少)。
- (b) 對:要比較更多 tag,多工器也變大。
- (c) 對:每一個 way 都需要一個 comparator。
- (d) 對:set 數變少,index bits 變少,tag bits 變多。
- (e) 對:要記錄更多 block 的使用順序。', 'BCDE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 54, 'truefalse', 'In the design of a multi-level processor cache, it is critical to balance between miss rate and miss penalty. The design of the first-level caches focuses on miss rate reduction, so larger cache blocks are desired to reduce: the miss rate. The design of the second-level caches puts emphasis on miss penalty improvement to avoid higher memory access latencies.', '錯。兩層的重點說反了:

- **L1** 重點在縮短 **hit time**,所以容量小、block 較小、associativity 較低。
- **L2** 重點在降低 **miss rate**(避免去存取很慢的 main memory),所以容量大、block 較大、associativity 較高。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 55, 'truefalse', 'The idea of using two levels of cache is that 1st level cache is to minimize the cache miss ratio and the 2nd level cache is to reduce the cache hit time.', '錯,說反了。**L1 要縮短 hit time**(小而快,配合 CPU 時脈);**L2 要降低 miss rate**(容量大,減少存取 main memory 的次數,也就是降低 L1 的 miss penalty)。', 'F');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 56, 'choice', 'Which of the following statements are true regarding inclusive cache?

(1) The top-level cache is a subset of the bottom-level cache.
(2) If a block A is presented in both L1 and L2 cache where L2 is inclusive of L1, evicting the block A from L1 will cause L2 to evict block A.
(3) Inclusive cache utilizes the available cache space more efficiently.
(4) Inclusive cache ensures data consistency in the bottom-level cache.
(5) None of the above.', '- (1) 對:inclusive 表示上層(L1)的內容一定也在下層(L2)。
- (2) 錯:方向相反。從 **L2** evict 時,為了維持 inclusion,L1 也要 evict(back-invalidation);從 L1 evict 不影響 L2。
- (3) 錯:同一份資料存在兩層,空間有重複,利用率反而比 exclusive cache 差。
- (4) 錯:inclusion 只保證 block「存在」於下層,不保證下層資料是最新的。若 L1 是 write-back,L1 的 dirty block 還沒寫回前,L2 的資料就是舊的。', '1');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 57, 'choice', 'In a modern computer system with multiple levels of caches (L1, L2, and possibly L3), which of the following statements about cache design and performance is/are FALSE?

(a) Increasing the cache block size (line size) beyond a certain point can reduce the miss rate, but it may also increase the miss penalty due to more data transfer on each miss.
(b) Write-back caches always require a write to main memory on every store instruction, ensuring data consistency at the expense of performance.
(c) The inclusion property states that everything in the L1 cache must also be present in the L2 cache, ensuring consistent copies of data across levels.
(d) Associative caches (with more ways) generally reduce the conflict miss rate but can have higher access latency and more complex hardware.
(e) A fully associative cache of the same size as a direct-mapped cache will always have a lower miss rate, but its hardware complexity and access time might be higher.', '- (a) **錯**:block size 超過某個程度後,block 數過少,miss rate 會**上升**,不是下降。
- (b) **錯**:這是 write-through 的描述;write-back 只在替換 dirty block 時才寫回。
- (c) 對:這是 inclusion property 的定義。
- (d) 對。
- (e) **錯**:不是「always」。在特定存取模式下,fully associative 搭配 LRU 可能反覆替換掉馬上要用的 block,miss rate 反而比 direct-mapped 高。', 'ABE');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 58, 'essay', 'Power of 2 is normally used in the design of a computer. Is it possible to construct a five-way set associatively cache? Why?', '**可以**。

位址切成 tag / index / offset 時,需要是 2 的冪次的是 **set 數**(index bits)和 **block size**(offset bits)。associativity(每個 set 有幾個 way)只決定每個 set 要比較幾個 tag、多工器要選幾路,不影響位址切法,所以 5-way 是可行的。

只是 cache 總容量 = set 數 × 5 × block size,不會是 2 的冪次,LRU 等替換邏輯的實作也比較不規則,所以實務上較少見。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 59, 'choice', 'Which of the following on-chip cache hierarchies are often implemented in modern processors?

(a) Split L1 data and instruction caches
(b) Combined L2 caches
(c) Split L2 data and instruction caches
(d) A write-through L2 cache', '- (a) 對:L1 分開,避免 IF 與 MEM 的 structural hazard。
- (b) 對:L2 通常是 unified,讓指令和資料動態共用空間,miss rate 較低。
- (c) 錯:L2 一般不分開。
- (d) 錯:L2 通常是 write-back;write-through 會讓 memory 流量太大。', 'AB');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 60, 'choice', 'Please answer which of the following statements are correct.

(a) Physical caches are implemented inside physical main memory.
(b) Physical caches do not need flush at context switching.', '- (a) 錯:physical cache 是指用 **physical address** 做 index / tag 的 cache,cache 本身仍是獨立的 SRAM,不在 main memory 裡。
- (b) 對:physical address 在不同 process 之間是唯一的,context switch 時不用 flush。virtual cache 才會因為不同 process 有相同的 virtual address 而需要 flush(或加上 PID)。', 'B');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 61, 'choice', 'Please answer which of the following statements are correct.

(a) Pure physical caches are in general slower than pure virtual caches.
(b) Virtual caches do not need address translation in at a cache hit.
(c) Modem physical caches carry out address translation in parallel with cache accesses.', '- (a) 對:physical cache 要先經過 TLB 做位址轉換才能存取 cache,比直接用 virtual address 存取的 virtual cache 慢。
- (b) 對:virtual cache hit 時直接用 virtual address 存取,不需要轉換;miss 時才要轉換。
- (c) 對:(Modem 應為 Modern 的筆誤)現代處理器多採 virtually indexed, physically tagged:用 page offset 做 index,同時查 TLB,兩者平行進行。', 'ABC');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 62, 'essay', 'The virtual memory subsystem and cache memories could interact in several ways. In particular, the cache memories could be accessed using virtual addresses. We will refer to this scheme as a virtually indexed, virtually tagged cache. The cache could be indexed using virtual addresses, but the tag compare could happen with physical addresses (virtually indexed, physically tagged). Finally, the cache could be accessed using only the physical address. Describe the virtues and drawbacks for each of these systems. Be sure to consider the case where two virtual addresses map to the same physical address.', '**1. Virtually indexed, virtually tagged(VIVT)**

- 優點:hit 時完全不需要位址轉換,TLB 不在關鍵路徑上,hit time 最短。
- 缺點:
  - **Aliasing(synonym)**:兩個 virtual address 對應到同一個 physical address 時,同一份資料可能在 cache 中有兩份,寫入其中一份後另一份就變舊,需要額外硬體或 OS 處理。
  - **Homonym**:不同 process 的相同 virtual address 對應到不同的 physical address,context switch 時要 flush cache,或在 tag 加上 process ID。
  - I/O 用 physical address,和 cache 互動時還要再轉換。

**2. Virtually indexed, physically tagged(VIPT)**

- 優點:用 virtual address 的 page offset 做 index,同時查 TLB,兩者平行,hit time 接近 VIVT;tag 用 physical address,不需要在 context switch 時 flush,也沒有 homonym 問題。
- 缺點:index + offset 的位元數受 page size 限制(cache 容量 ≤ page size × associativity),否則 index 會用到會被轉換的位元而出現 aliasing,需要額外處理(例如 page coloring)。在這個限制內,兩個 virtual address 對應到同一個 physical address 時 index 相同,不會有 aliasing。

**3. Physically indexed, physically tagged(PIPT)**

- 優點:沒有 aliasing 和 homonym 問題,context switch 不用 flush,設計最簡單,I/O 與 coherence 處理也最直接。
- 缺點:每次存取都要先經過 TLB 轉換才能存取 cache,TLB 在關鍵路徑上,hit time 最長。', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 63, 'essay', 'Hit time, miss rate and miss penalty are three metrics for cache optimizations. Therefore, the cache optimization can be classified into five categories: I. Reducing the hit time, II. Increasing cache bandwidth, III. Reducing the miss penalty, IV. Reducing the miss rate, and V. Reducing the miss penalty or miss rate via parallelism. Please classify the following cache optimizations according to the categories (I to V): (a) Trace caches (b) Larger block size (c) Critical word first (d) Avoiding address translation (e) Small and Simple caches (f) Compiler prefetching (g) Multibanked caches (h) Non-blocking caches (i) Multilevel caches (j) Hardware prefetching (k) Way prediction', '- **I. Reducing the hit time**:(a) Trace caches、(d) Avoiding address translation、(e) Small and simple caches、(k) Way prediction
- **II. Increasing cache bandwidth**:(g) Multibanked caches、(h) Non-blocking caches
- **III. Reducing the miss penalty**:(c) Critical word first、(i) Multilevel caches
- **IV. Reducing the miss rate**:(b) Larger block size
- **V. Reducing the miss penalty or miss rate via parallelism**:(f) Compiler prefetching、(j) Hardware prefetching

(分類依 Hennessy & Patterson《Computer Architecture》的 cache 最佳化整理)', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 64, 'essay', 'Suppose we summarize the cache optimization techniques with "+" meaning that the technique improves the factor, "-" meaning it hurts that factor, and blank meaning it has no impact. For example, items (1), (2), (3), and (4) are all blank. Given the following table, please identify which items are "+" and which items are "-" (in an increasing order).

Each technique has four items: Hit time / Bandwidth / Miss penalty / Miss rate.

- Banked caches:(1) / (12) / (23) / (34)
- Compiler techniques to reduce cache misses:(2) / (13) / (24) / (35)
- Compiler-controlled prefetching:(3) / (14) / (25) / (36)
- Critical word first and early restart:(4) / (15) / (26) / (37)
- Hardware prefetching of instructions and data:(5) / (16) / (27) / (38)
- Merging write buffer:(6) / (17) / (28) / (39)
- Nonblocking caches:(7) / (18) / (29) / (40)
- Pipelined cache access:(8) / (19) / (30) / (41)
- Small and simple cache:(9) / (20) / (31) / (42)
- Trace caches:(10) / (21) / (32) / (43)
- Way-prediction cache:(11) / (22) / (33) / (44)', '**"+"**:9, 10, 11, 12, 18, 19, 25, 26, 27, 28, 29, 35, 36, 38, 43

**"-"**:8, 42

各技術的影響:

- Banked caches:bandwidth +(12)
- Compiler techniques:miss rate +(35)
- Compiler-controlled prefetching:miss penalty +(25)、miss rate +(36)
- Critical word first and early restart:miss penalty +(26)
- Hardware prefetching:miss penalty +(27)、miss rate +(38)
- Merging write buffer:miss penalty +(28)
- Nonblocking caches:bandwidth +(18)、miss penalty +(29)
- Pipelined cache access:hit time -(8)、bandwidth +(19)
- Small and simple cache:hit time +(9)、miss rate -(42)
- Trace caches:hit time +(10)、miss rate +(43)
- Way-prediction:hit time +(11)

(依 Hennessy & Patterson《Computer Architecture》的 cache 最佳化總表)', NULL);
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 65, 'choice', 'Which of the following is (are) true about cache?

(a) Cache is pronounced as [kætʃ].
(b) When a write operation is observed to a location that a cache has a copy of, the cache controller invalidates its own copy of the snooped memory location, which forces a read from main memory of the new value on its next access. This is the write-invalidate cache coherency protocol.
(c) When a cache write miss occurs, the written data are directly updated in the next level of memory. This is the write-around policy.
(d) When a cache write hit occurs, the written data are only updated in the cache without writing to the next level of memory. This is the write-back policy.', '- (a) 錯:cache 唸作 [kæʃ](同 cash),[kætʃ] 是 catch。
- (b) 對:snooping 到其他處理器寫入時,把自己的副本設為 invalid,下次存取時重新讀取最新值。
- (c) 對:write-around(no-write-allocate)。
- (d) 對。', 'BCD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 66, 'choice', 'Which of the following statements about caches are not correct?

(a) A one-way set associative cache performs the same as a direct-mapped cache.
(b) Split cache applies parallel caches to improve cache speed.
(c) Translation look-aside buffer (TLB) is a cache for page table and can help accessing virtual memory faster.
(d) Write-through caches have better consistency between main memory and cache.
(e) All of the above are correct.', '(a) 到 (d) 都正確:

- (a) 1-way set associative 就是 direct-mapped。
- (b) split cache 把 instruction cache 與 data cache 分開,可以平行存取,提高 bandwidth。
- (c) TLB 是 page table 的 cache。
- (d) write-through 每次寫入都同步更新 memory,一致性較好。

所以選 (e)。', 'E');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 67, 'choice', 'Which of the following is (are) true?

(a) Caches can be used to store instructions as well as data. An instruction cache is accessed at a latter pipeline stage called MEM.
(b) For a cache memory of some fixed size, the larger the cache block size is the smaller the tag memory the cache uses.
(c) For a direct-mapped cache, since a cache block is addressed by the different index value, therefore no address tag is the same in the tag memory.
(d) For a two-way set associative cache, two cache blocks are indexed at the same time.', '- (a) 錯:instruction cache 在 **IF** stage 存取,MEM stage 存取的是 data cache。
- (b) 對:容量固定時 block 越大,block 數越少,需要存的 tag 越少。
- (c) 錯:不同 index 的 entry 可以存相同的 tag(例如位址 0x0000 和 0x0040 的 tag 可能相同,只是 index 不同)。
- (d) 對:同一個 index 會同時讀出 set 中的兩個 block,平行比較 tag。', 'BD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 68, 'choice', 'Which of the following is (are) true?

(a) For a fixed size cache memory, the smaller the line size is the smaller the spatial locality the cache has.
(b) For a fixed size cache memory, the larger the line size is the smaller the temporal locality the cache has.
(c) For a direct-mapped cache, no address tag is the same in the tag memory.
(d) For a fully set associative cache, no address tag is the same in the tag memory.', '- (a) 對:line 越小,一次帶進來的相鄰資料越少,能利用的 spatial locality 越少。
- (b) 對:容量固定時 line 越大,line 數越少,能同時保留的不同資料區塊越少,不利於 temporal locality。
- (c) 錯:不同 index 的 entry 可以有相同的 tag。
- (d) 對:fully associative 沒有 index,tag 就是整個 block address,同一個 block 不會重複存放,所以 tag 不會重複。', 'ABD');
INSERT INTO questions (chapter_id, number, type, content, answer, correct) VALUES (3, 69, 'choice', '請問下列關於Cache記憶體的技術與理論，下列哪些敘述是正確的？

(a) Cache記憶體能發揮效能，是因為locality of references。
(b) Cache記憶體能發揮效能，是因為Moore''s law。
(c) Direct mapped cache可以採用best-fit演算法，讓一個block在run-time放到最佳的cache line位置。
(d) 在4-way set associate cache中，每個cache block只能放在固定四個memory block中的一個。
(e) 在miss ratio是0.1%時，在使用讀寫速度是記憶體十倍的cache後，讀寫速度可以是原來的九倍以上。', '- (a) 對。
- (b) 錯:Moore''s law 是電晶體數量的成長趨勢,跟 cache 為什麼有效無關。
- (c) 錯:direct mapped 中每個 block 的位置是固定的(address mod block 數),沒有選擇空間。
- (d) 錯:說反了。應該是每個 **memory block** 只能放在對應 set 的**四條 cache line** 之一。
- (e) 對:設 memory 存取時間為 1,cache 為 0.1。平均存取時間 = 0.999 × 0.1 + 0.001 × 1 ≈ 0.1009(若 miss 時要先查 cache 再存取 memory,則約為 0.101),加速約 1 / 0.101 ≈ 9.9 倍,大於 9 倍。', 'AE');

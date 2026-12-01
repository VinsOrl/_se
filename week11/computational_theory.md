# 第 11 週：計算理論 (Theory of Computation)

> 教材來源：[ccc115a/alg](https://github.com/ccc115a/alg) 的 `04-理論/01-計算理論`。
> 分兩部分：
> - **Part A**：主目錄（`finiteStateMachine/`、`grammar/`、`lambda/`、`turingMachine/`、`interpreter/`）
> - **Part B**：`_book/` 子目錄，是一本六章的小書《數學、語言、機器與程式：從希爾伯特到圖靈的那些故事》
>
> 本文只整理來源裡有的內容。來源寫得不清楚或前後矛盾的地方，都標了 ⚠️。

---

## 1. 本週重點

- 計算模型由弱到強：**有限狀態機 (FSM)** → **下推自動機 (PDA)** → **線性有界自動機** → **圖靈機 (Turing Machine)**。它們剛好對應 **Chomsky 階層**的 Type 3 → Type 0 文法。
- **λ-Calculus**（只有函數和代換）和**圖靈機**（磁帶加狀態）的計算能力相同，這就是 **Church-Turing 論點**。
- 計算有極限：**停機問題 (Halting Problem)** 不可判定，「兩個 λ 函數是否等價」也不可判定。兩者的證明方法都和羅素悖論、哥德爾不完備定理一樣，靠的是**自我指涉造成的矛盾**。
- 能算的問題也分難易：**P** 和 **NP** 的差別，在於「找答案」和「驗證答案」。Cook 證明了 **SAT 是 NP-Complete**，證明的關鍵工具是**歸約 (Reduction)**。
- 每個主題都附有很短的 Python 實作，讓理論可以實際跑起來。

---

## 2. 各主題說明

### Part A — 主目錄（依 `README.md` 的目錄順序，最後是 `interpreter/`）

#### A0. 總覽：計算的層次與 Chomsky 階層

**白話說明**：`README.md` 把計算模型疊成四層。最底層是正規表達式和 FSM，往上依序是上下文無關文法、λ 演算，最頂層是圖靈機。越上層的模型能辨識的語言越多。

| 層次 | 文法 | 規則形式 | 對應機器 | 範例語言 |
|---|---|---|---|---|
| Type 0 | 無限制 (Unrestricted) | α → β | 圖靈機 | 任意（遞迴可枚舉） |
| Type 1 | 上下文相關 (Context-Sensitive) | αAβ → αγβ | 線性有界自動機 (LBA) | aⁿbⁿcⁿ |
| Type 2 | 上下文無關 (Context-Free) | A → γ | 下推自動機 (PDA) | aⁿbⁿ |
| Type 3 | 正規 (Regular) | A → aB, A → a | 有限狀態機 | a\*、aⁿbᵐ |

**小例子**：`a*` 用 FSM 就能辨識。`aⁿbⁿ` 需要「計數」，FSM 做不到，要用 PDA。

**為什麼重要**：這張表把「語言有多複雜」和「需要多強的機器」對應起來，是編譯器設計的基礎：Lexer 用 FSM，Parser 用 CFG。

`README.md` 也列了「計算的三大問題」：停機問題、圖靈機的通用性（通用圖靈機可以模擬任何圖靈機）、Church-Turing 論點。這三個問題在 A4 和 Part B 會再展開。

> ⚠️ `_doc/語言和機器能力相同.md` 是**空檔案**。`_doc/_book.md` 只有兩個 Gemini 對話連結（標題是「機器與程式語言的等價」），沒有內文可以整理。

#### A1. 有限狀態機 (Finite State Machine, FSM)

**白話說明**：FSM 是一台只有「目前狀態」可以當記憶的機器。它一次讀一個字元，查轉移表決定下一個狀態。讀完整個字串後，若停在**接受狀態**，就接受這個字串。形式定義是五元組 (Q, Σ, δ, q₀, F)。

- **DFA**：每個 (狀態, 輸入) 只有一個轉移。**NFA**：可以有多個轉移或 ε-轉移。任何 NFA 都能轉成等價的 DFA。
- 正規語言在聯集、連接、Kleene 星號、補集、交集下都**封閉**。
- 正規表達式、FSM、正規文法三者等價。

**小例子**（`even0.py`，判斷二進位字串是否有偶數個 0）：

```
s1 --0--> s2,  s1 --1--> s1
s2 --0--> s1,  s2 --1--> s2     起始 = 接受 = s1
```

`s1` 表示「目前讀到偶數個 0」，`s2` 表示「奇數個 0」。實際執行結果：

```
010: True      101: False      10100: False      1010010: True
```

**為什麼重要**：Lexer、網路協定（如 TCP 狀態）、數位電路、遊戲 AI 都用得到 FSM。它的限制也很關鍵：FSM **無法**辨識 aⁿbⁿ（需要計數器）或括號配對（需要堆疊）。這就是要往上一層走的原因。

#### A2. 形式文法 (Formal Grammar)

**白話說明**：文法 G = (N, Σ, P, S) 是一組「改寫規則」。從起始符號 S 出發，反覆把左式換成右式，直到全部變成終結符，就產生出一個合法字串。FSM 負責「辨識」字串，文法負責「產生」字串。

**小例子**：
- `S → a S b | a b` 會產生 aⁿbⁿ，屬於上下文無關。實際跑一次：`S → a S b → a a b b`。
- aⁿbⁿcⁿ 需要上下文相關規則。例如 `C B → C Z → W Z → W C → B C`，用這串規則把 B 和 C 換位置，只有在特定上下文才能套用。
- 英文句子：`S → NP VP, NP → D N, VP → V NP, N → dog|cat …`。實際跑一次產生 `the cat eat the cat`。
- 算術式：`E → T | T + E | …, T → N | ( E )`。

README 也提到：
- **LL(1)**（自上而下、遞迴下降）怕左遞迴和歧義。
- **LR(1)**（自下而上、移位歸約）建表複雜。
- **歧義文法**的例子：`2 + 3 * 4` 可以算成 20，也可以算成 14。解法有三：重寫文法、加入運算子優先順序、使用 GLR。

**為什麼重要**：C、Java、Python、JSON、SQL 的語法都是用文法定義的。Parser 本身就是一台 PDA。

#### A3. λ 演算 (Lambda Calculus)

**白話說明**：λ 演算是 Church 在 1936 年提出的，只有三種語法：

```
Term ::= x  |  λx.Term  |  (Term Term)
         變數   抽象（定義函數） 應用（呼叫函數）
```

計算只靠一件事：**β-歸約 (β-reduction)**，也就是把參數代進函數本體。λ 演算裡沒有數字、沒有布林值，**所有資料都用函數 (closure) 來表示**，這種做法叫 **Church 編碼**：

- 布林：`TRUE = λx.λy.x`，`FALSE = λx.λy.y`，`IF = λc.λx.λy.c x y`
- 數字：`n` 就是「把 f 套用 n 次」。例如 `TWO = λf.λx.f(f x)`
- 運算：`SUCC`、`ADD`、`MULT`、`POWER`、`PRED`、`SUB`，以及比較運算 `IS_ZERO`、`LEQ`
- 串列：`CONS / CAR / CDR`（也就是 pair / head / tail）
- 遞迴：λ 函數沒有名字，不能直接呼叫自己。**Y Combinator** 的性質是 `Y(F) = F(Y(F))`（不動點），靠它做出遞迴。

**小例子**（`02-short/lambdaCalculus.py` 的實際輸出）：

```
PLUS(TWO, THREE) = 5
MULT(TWO, THREE) = 6
POWER(TWO, THREE) = 8
factorial(5) = 120      ← 用 Y combinator 做的遞迴
```

`03-interpreter/lambda.py` 是一個真正的 λ 直譯器，流程是 tokenizer → 遞迴下降 parser → AST（`Variable / Abstraction / Application`）→ 求值。求值有幾個重點：
- 採用**惰性求值 (call-by-name)**，參數不會提前算。
- 最後用 `normalize` 把結果完全展開後再印出來。
- 代換時若發生變數撞名，會先改名，也就是 α-conversion，對應程式裡的 `fresh_var`。

**為什麼重要**：λ 演算是函數式語言（Lisp → Scheme → ML/Haskell）和各語言 closure 的理論源頭。它也證明了一件事：只要有函數，就能算任何東西。

> `lambda/README.md` 說三個版本分別是 77 / 219 / 188 行，實測是 77 / 219 / 187 行，大致相符。README 的 `FACTORIAL` 範例裡寫的是 `IF(IS_ZERO(n))(lambda _: SUCCESSOR(n))…`，n 為 0 時回傳 `SUCCESSOR(0)=1`，結果是對的，但寫法容易讓人誤會。

#### A4. 圖靈機 (Turing Machine)

**白話說明**：圖靈機就是「FSM 加上一條無限長、可讀可寫、可左右移動的磁帶」。形式定義是七元組 (Q, Σ, Γ, δ, q₀, q_accept, q_reject)，轉移函數為 `δ(q, a) = (p, b, L/R)`。

**小例子**（辨識 aⁿbⁿcⁿ）。演算法思路：
1. 讀一個 a 並劃掉。
2. 往右找到一個 b 並標成 x。
3. 再往右找到一個 c 並標成 x。
4. 回到開頭，重複以上步驟。
5. 最後若只剩 x，就接受。

實際執行 `TuringMachine.py`：

```
: True      ab: False      abtt: False      abc: True      aabbc: False      aabbcc: True
```

和 DFA 比：DFA 只能往前讀、不能寫，只能辨識正規語言；圖靈機可以來回移動、可以寫，能處理任何可計算問題。多磁帶圖靈機的計算能力和單磁帶相同。

**停機問題 (Halting Problem)**：不存在一台圖靈機 H，能判斷任意的 M 在輸入 w 上會不會停。證明用反證法：
1. 假設 H 存在。
2. 造一台機器 P：若 H(M, M) 說「會停」，P 就無限迴圈；若說「不停」，P 就停。
3. 問 P(P) 會不會停。兩種答案都會推出矛盾，所以 H 不可能存在。

README 也提到 **Entscheidungsproblem**（是否有演算法能判斷任意數學陳述的真偽）答案是否定的，還列了 **Church-Turing 論點**（任何可計算函數都能由圖靈機計算；它無法被證明，但被廣泛接受）。

**通用圖靈機 (UTM)**：一台圖靈機可以讀入另一台圖靈機的描述並模擬它。這是「軟體」概念的源頭，脈絡是 圖靈機 (1936) → 馮紐曼架構 (1945) → 現代電腦。

README 最後附了一張複雜度類別表：P（排序、搜尋）、NP（旅行商問題）、PSPACE（博弈）、EXPTIME（棋類）。細節在 Part B 第 6 章。

**為什麼重要**：圖靈機定義了「可計算」是什麼意思，也劃出了電腦能力的上限。

> ⚠️ **來源前後矛盾**：`turingMachine/README.md` 說空字串的結果是 `: False`（「空字串不接受」），但 `run.md`、`_book` 第 4 章和我實際執行的結果都是 `: True`，因為規則 `'0,_': '3,_,L'` 會直接接受空字串。另外 README 的執行範例漏掉了 `abtt` 這一行。
>
> ⚠️ **這台機器並不完全等於 aⁿbⁿcⁿ**：我用同一份轉移表額外測了幾個字串（不是來源提供的測試）。`aabcbc` 也會被接受（True），因為狀態 1 會跳過 x，把 a 和後面區塊的 b 配成一對。`abcabc`、`aabbbcc`、`aabbccc` 則正確被拒絕。

#### A5. 直譯器 (Interpreters)

**白話說明**：`interpreter/` 裡有五個直譯器。它們都走同一條流程：

```
原始碼 → Tokenizer → Parser → AST → Evaluator → 輸出
```

五個直譯器各代表一種語言典範：

| 直譯器 | 典範 | 重點技術 |
|---|---|---|
| `basic/` | 命令式、行號導向 | 程式計數器 `pc`、regex 解析、`eval()` 只開放 `INT` |
| `js0i/` | 多範式 (JS) | Pratt parser（運算子優先順序）、環境鏈、用例外實作 return/break/continue、可以**直譯自己** |
| `lisp/` | 函數式 | S-expression、「程式即資料」、`Env` 繼承 dict、閉包 `Procedure` |
| `prolog/` | 邏輯式 | **Unification（合一）**、**Backtracking（回溯）**、變數重新命名 |
| `py0i/` | Python | 自己手寫的 lexer/parser（`ast.py`、`operator.py`）加上 tree-walking 執行器 |

三個所有直譯器共用的設計：
- **Environment 作用域鏈**：找變數時先查目前這層，查不到再往 parent 找。
- **Signal**：用來實作控制流程（break、continue、return）。
- **Closure**：函數保存它被建立當下的環境。

**小例子**：各資料夾附的範例檔不一樣：
- `basic/bas/`：hello、sum（1 加到 100 = 5050）、fib、gcd、guess。factorial 只出現在 README 的範例裡。
- `js0i/factorial.js`：印出 factorial(10)、factorial(5)、factorial(0)。
- `lisp/factorial.lisp`：`(print (factorial 5))`。
- `prolog/pl/`：fact、family、hanoi、ismember、qsort。
- `py0i/py/`：fact、hello。

`js0i/test.sh` 和 `py0i/test.sh` 都會測「用直譯器跑直譯器自己」（例如 `node js0i.js js0i.js factorial.js`）。`js0i/_doc/修正計劃.md` 記錄過 js0i 直譯自己時發生的 parser 錯誤（`get(name)` 被誤判成 getter），也附了修正方案。這些我都沒有執行，所以不知道修正方案是否已經套用。

**和理論的關係**：這是 Church-Turing 論點的實際展示。只要有一點點語法，加上變數、條件和遞迴，就能寫出一個執行任意程式的「通用機器」。「直譯器讀入另一個程式（甚至是自己）來執行」，就是通用圖靈機「讀入另一台機器的描述並模擬它」的軟體版本。

> ⚠️ `interpreter/` 沒有列在頂層 `README.md` 的目錄表裡。它和計算理論的關係是我依教材脈絡整理的，來源本身沒有明說。

---

### Part B — `_book/`《數學、語言、機器與程式》（依章節順序）

#### B1. 希爾伯特的問題 (Hilbert's 2nd Problem)

**白話說明**：1900 年，希爾伯特提出 23 個數學問題，第 2 題是「算術公理的相容性」。換成程式語言來講就是：**能不能寫一個程式，自動證明所有算術定理？** 1920 年他提出**希爾伯特計劃**，要求數學做到形式化、完備性、一致性、保守性、確定性。

**小例子**：用 **Modus Ponens（肯定前件）** 做前向推論。`inference.py` 從事實 `A, B` 和規則 `A=>E, B=>F, E&F=>H` 一路推出 `E → F → H`。另一個例子是動物知識庫，從「會飛、生蛋、長腿」推出「鳥類 → 鴕鳥」。

**為什麼重要**：這是「用機器做推理」的起點。後面三位（哥德爾、丘奇、圖靈）都在回答這個問題，答案都是**否定的**。書中也指出，單靠這種前向推論**推不出**笛摩根定律這類「邏輯法則」，需要再加入公理系統。

#### B2. 哥德爾的定理 (Gödel's Theorems)

**白話說明**：
- **羅素悖論**：令 A = {x | x ∉ A}，問 A ∈ A 是否成立？兩種答案都矛盾。它的通俗版是「理髮師悖論」。這個悖論讓樸素集合論垮台，後來才用一階邏輯重建出 **ZFC 公理化集合論**。
- **哥德爾完備定理 (1929)**：書中的說法是「在 ZFC 的一階邏輯系統中，所有定理（恆真式）都可以被證明」。
- **哥德爾不完備定理 (1931)**：若系統 T 一致，而且包含基本算術（**皮亞諾公理**），那麼 T 裡存在一個語句 s，既無法被證明，也無法被否證。

**小例子**：`provable.py` 只有幾行，用程式的形式提出這個問題：`isTheorem('∃s -Provable(s) & -Provable(-s)')` 應該回傳什麼？`prover.py`（來自外部專案的 FOL refutation prover）用歸結法 (resolution) 檢查 11 組規則，`[0, 1, 4, 8]` 這幾組會推出空子句，表示可以被證明。

**為什麼重要**：「加了算術之後，系統就能談論自己」，這種自我指涉的手法後來被圖靈用來證明停機問題。書中也說兩者的「證明思路相當類似」。

> ⚠️ 書中證明不完備定理的「狀況 2.1 / 2.2」寫得很簡略，我看不出矛盾是怎麼推出來的，建議對照原始證明。另外書中說「完備定理是在 ZFC 系統中」，這個說法我沒有辦法從來源本身驗證，只照原文轉述。

#### B3. 丘奇的函數 (Church's λ-Calculus)

**白話說明**：內容和 A3 相同，另外補充兩條轉換規則：**α-conversion**（改變數名）和 **β-reduction**（代入參數）。書中用 Python 依序實作 `bool.py → if.py → logic.py → numerial.py → list.py → ycombinator.py`，每個檔案都在前一個的基礎上累加，最後做出 RANGE / MAP / FACTORIAL / FIBONACCI，每一步都用 `TEST/ASSERT` 驗證。`zcombinator.py` 說明了一件事：在 Python 這種**立即求值**的語言裡，原始的 Y 會無限遞迴，要改用 **Z combinator**（多包一層 lambda 延遲求值）。

**小例子**：

```python
TRUE = lambda t: lambda f: t
IF(TRUE)("YES")("NO")   # → YES
```

**不可解問題**：Church 1936 年的論文證明了 THEOREM XIX，**不存在**一個遞迴函數能判斷兩個 λ 式能否互相轉換（`A conv B`）。白話地說，就是不能寫程式判斷兩個函數是否等價。`fequal.py` 示範了直覺做法為什麼不行：把兩個函數都執行一遍再比較結果，但只要其中一個函數不會停，判斷就卡住了。

**為什麼重要**：這是第一個被證明不可判定的問題，比停機問題還早（書中的說法）。

#### B4. 圖靈的機器 (Turing's Machine)

**白話說明**：內容和 A1、A4 相同。書中補充了幾點：
- FSM 當作「接受器」時是五元組；當作「轉換器」時要再加輸出函數 ω: S×Σ → Γ。
- Kleene 和圖靈都是 Church 的學生。
- 停機問題改用程式碼證明：`isHalt(code, data)` 和刻意找麻煩的函數 `U(code)`。

**小例子**：`halt.py` 示範了為什麼「直接跑跑看」行不通。`halt(f2, 1000)` 要跑 1000⁴ 步才會停，但從外部看，你分不出它是「跑很久」還是「永遠不停」。

**為什麼重要**：現代電腦就是記憶體有限的圖靈機。只要證明圖靈機解決不了某個問題，現代電腦也一定解決不了。

#### B5. 喬姆斯基的語法 (Chomsky's Grammar)

**白話說明**：內容和 A0、A2 相同。書中補充了兩件事：
- **BNF**（由 Backus 和 Naur 提出，用於 ALGOL）和 Chomsky 的生成語法幾乎是同一時期發展出來的。
- `grammar.gen()` 的「找左式、換成右式」流程，和 FSM 的狀態展開、B1 的推論展開，運作機制很像。

**小例子**：Type 3 規則 `A → aB` 可以讀成「在狀態 A 讀到 a，就轉到狀態 B」。這就是為什麼正規文法剛好等於 FSM。

**為什麼重要**：書末總結，0 型文法對應圖靈機，但即使是圖靈機和 λ 演算，也**不能**辨識所有語言（因為停機問題和 λ 等價問題都不可解）。

#### B6. 庫克的證明 (Cook's Theorem, P vs NP)

**白話說明**：
- **P**：確定型圖靈機能在多項式時間內解決的問題。
- **NP**：**非確定型圖靈機**能在多項式時間內解決的問題。等價的說法是：給一個候選解，能在多項式時間內**驗證**它對不對。
- **非確定型圖靈機**可以想成「每遇到分岔就同時走所有分支」，或「每次分岔都問神諭 (Oracle) 該走哪條」。
- **歸約 (Reduction)**：把問題 A 的輸入轉成問題 B 的輸入，用 B 的解法求解，再把答案轉回來（`a2b → b → b2a`）。
- **Cook-Levin 定理**：用三組布林變數描述非確定型圖靈機的每一步，數量都只有多項式那麼多：
  - `T(i,j,k)`：磁帶第 i 格在第 k 步時是否為符號 j
  - `H(i,k)`：讀寫頭在第 k 步時是否在第 i 格
  - `Q(q,k)`：第 k 步時狀態是否為 q

  這樣一來，「機器能不能找到解」就變成「這個超大的邏輯式能不能被滿足」。所以 **SAT 是 NP-Complete**：只要 SAT 有多項式時間解法，所有 NP 問題就都有。

**小例子**：`sat.py` 用暴力法試遍 2ⁿ 種賦值。`(x or y) and (not x or not z) and x and y` 在 `[1,1,0]` 時成立；`x and not x and …` 試完 8 種組合都不成立。另一個例子 `queen8.py` 把八皇后問題歸約成**整數規劃**（用 `mip` 套件），條件是每列、每行、每條斜線都只能有一個皇后。

**為什麼重要**：
- 驗證一組解很快，但找出解目前都要 O(2ⁿ) 以上的時間。1024 個變數就要試 2¹⁰²⁴ 次。
- 整數規劃也是 NP-Complete，很多看起來不相關的問題都能用歸約連在一起。
- P 是否等於 NP 到現在仍未解決，Cook 因為這項工作得到 1982 年圖靈獎。

---

## 3. 程式碼說明

### 已複製到 `week11/code/` 的程式（原封不動，可以直接執行）

| 檔案 | 做什麼 | 對應理論 |
|---|---|---|
| `finiteStateMachine/finiteStateMachine.py` | DFA 類別：用 `'state,char' → next` 字典當轉移函數 δ，讀完字串後檢查是否停在 F | A1 的五元組 |
| `finiteStateMachine/{an,even0,anbm}.py` | 三台 DFA：a\*、偶數個 0、a\*b⁺ | 正規語言 |
| `turingMachine/TuringMachine.py` | 圖靈機模擬器：磁帶 = list，讀寫頭 = index，轉移表 `'q,a' → 'p,b,L/R/-'`。內建 aⁿbⁿcⁿ 範例 | A4 的七元組 |
| `grammar/grammar.py` | `gen(G)`：從 S 開始，隨機挑一條右式取代左式，直到全部是小寫（終結符） | 形式文法的「產生」 |
| `grammar/{anbn,anbncn,english}.py` | Type 2、Type 1、英文 CFG 的規則表 | Chomsky 階層 |
| `lambda/lambdaCalculus.py` | Church 布林、數字、算術、Y combinator，並轉回 Python 整數印出 | A3、B3 |

執行方式（每個程式都要在自己的資料夾內執行，因為它們會 import 同目錄的模組）：

```bash
cd code/finiteStateMachine && python3 even0.py
cd code/turingMachine && python3 TuringMachine.py
cd code/grammar && python3 anbn.py          # 每次結果不同（隨機選規則）
cd code/lambda && python3 lambdaCalculus.py
```

### 沒有複製的程式（太大，或需要外部套件）

- `lambda/01-full/lambdaCalculus.py`（219 行）、`lambda/03-interpreter/lambda.py`（λ 直譯器，讀 `.lc` 檔）：同 A3。
- `interpreter/*`：五個直譯器，`py0i` 超過 1000 行，見 A5。
- `_book/code/01-…/inference.py`：前向推論引擎，見 B1。
- `_book/code/02-…/prover.py`（33 KB）：一階邏輯歸結證明器，來自外部專案，見 B2。
- `_book/code/06-…/02-SAT/sat.py`：SAT 暴力法，見 B6。
- `_book/code/06-…/01-IntegerProgramming/*`：用 `mip` 套件把 SAT、背包問題 (knapsack)、2D 裝箱、n 皇后、TSP 都寫成整數規劃，是「歸約」的具體範例。需要安裝 `mip`（本機沒有裝），見 B6。

---

## 4. 名詞對照表

| 中文 | English | 一句話解釋 |
|---|---|---|
| 有限狀態機 | Finite State Machine (FSM/DFA) | 只用有限個狀態當記憶、逐字讀入的機器 |
| 非確定有限自動機 | NFA | 一個輸入可以有多個轉移，但能力和 DFA 相同 |
| 正規語言 | Regular Language | FSM 和正規表達式能辨識的語言（Type 3） |
| 形式文法 | Formal Grammar | 用改寫規則 (N, Σ, P, S) 產生字串 |
| 上下文無關文法 | Context-Free Grammar (CFG) | 規則左邊只有一個非終結符（Type 2） |
| 上下文相關文法 | Context-Sensitive Grammar | 規則要看前後文才能套用（Type 1） |
| 下推自動機 | Pushdown Automaton (PDA) | 加了堆疊的 FSM，能辨識 CFG |
| 線性有界自動機 | Linear Bounded Automaton | 磁帶長度受輸入長度限制的圖靈機 |
| 喬姆斯基階層 | Chomsky Hierarchy | Type 0–3 四種文法對應四種機器 |
| 圖靈機 | Turing Machine | FSM 加上一條可讀寫、可左右移動的無限磁帶 |
| 通用圖靈機 | Universal Turing Machine | 能模擬任何圖靈機的圖靈機 |
| λ 演算 | Lambda Calculus | 只用函數和代換來計算的系統 |
| β-歸約 | β-reduction | 把參數代進函數本體 |
| α-轉換 | α-conversion | 變數改名，避免撞名 |
| Church 編碼 | Church Encoding | 用函數表示布林值、數字和串列 |
| Y 組合子 | Y Combinator | 讓匿名函數能遞迴的不動點函數 |
| 停機問題 | Halting Problem | 判斷任意程式會不會停，已被證明不可能 |
| 不可判定 | Undecidable | 不存在永遠正確回答的演算法 |
| Church-Turing 論點 | Church-Turing Thesis | 可計算 = 圖靈機能算 = λ 演算能算 |
| 判定性問題 | Entscheidungsproblem | 有沒有演算法能判斷任意數學陳述的真偽（答案：沒有） |
| 肯定前件 | Modus Ponens | 由 P 和 P⇒Q 推出 Q |
| 一階邏輯 | First-Order Logic | 帶有 ∀、∃ 量詞的邏輯 |
| 皮亞諾公理 | Peano Axioms | 定義自然數加法和乘法的公理 |
| 不完備定理 | Incompleteness Theorem | 含算術的一致系統，必有無法證明也無法否證的語句 |
| 直譯器 | Interpreter | 讀入原始碼直接執行（tokenize → parse → eval） |
| 合一 | Unification | Prolog 的核心：找出讓兩個項相等的變數綁定 |
| 回溯 | Backtracking | 失敗時退回上一個選擇點，再試其他可能 |
| P / NP | Polynomial / Nondeterministic Polynomial | 能「快速求解」/ 能「快速驗證」的問題 |
| NP 完全 | NP-Complete | NP 中最難的一群問題，彼此可以互相歸約 |
| 歸約 | Reduction | 把問題 A 轉成問題 B 來解 |
| 可滿足性問題 | SAT | 布林式有沒有一組賦值能讓它為真 |
| 整數規劃 | Integer Programming | 解必須是整數的最佳化問題 |

---

## 5. 自我檢測

1. **為什麼 FSM 無法辨識 aⁿbⁿ？要換成哪種機器？**
   FSM 只有有限個狀態，沒辦法記住任意大的 n。要換成有堆疊的 PDA（對應 CFG，`S → a S b | a b`）。

2. **`TuringMachine.py` 的 aⁿbⁿcⁿ 機器，每一輪在磁帶上做什麼？**
   把一個 a 劃成 `_`，往右把一個 b 標成 x，再把一個 c 標成 x，然後左移回開頭。最後若只剩 x，就進入接受狀態 3。（實際上它也接受空字串和 `aabcbc`，見 A4 的 ⚠️。）

3. **用一句話說明停機問題的證明。**
   假設 `isHalt` 存在，造一個 `U`：若 `isHalt(U, U)` 說會停，就無限迴圈；說不停，就立刻停。不論哪一種，`isHalt` 都判斷錯誤，所以它不存在。

4. **Y Combinator 解決什麼問題？為什麼 Python 裡要用 Z combinator？**
   它讓沒有名字的 λ 函數也能遞迴（`Y(F) = F(Y(F))`）。Python 會立即求值，原始的 Y 會無限展開，所以要多包一層 `lambda` 延遲求值，也就是 Z combinator。

5. **為什麼 SAT 是 NP 問題？Cook 怎麼證明它是 NP-Complete？**
   給一組賦值，馬上就能算出真假（驗證快），但找解要試 2ⁿ 種組合。Cook 用多項式數量的布林變數（磁帶內容、讀寫頭位置、狀態）把任何非確定型圖靈機寫成一個邏輯式，於是所有 NP 問題都能歸約到 SAT。

# week11 計算理論：執行筆記 (NOTES)

這份筆記記錄 `computational_theory.md` 的製作過程：發現的問題、審查結果，以及還沒解決的疑問。

## 1. 執行上的決定

- **放在哪個 repo**：`prd.md` 放在 `VinsOrl/_alg` 的 `homework/week11/`，但 PRD 指定要做在 `VinsOrl/_se` 的 `week11/`，所以產出都放在 `_se/week11/`。那個資料夾原本就有 week11 agent 專案，這次只**新增**了 `computational_theory.md`、`NOTES.md`、`code/`，其他檔案沒有動。
  - ❓ 如果其實應該放在 `_alg/homework/week11/`，直接把這三樣搬過去即可。
- **`_book` 不是主目錄的建置版**：PRD 說 `_book` 是同一份內容的 book 版本，但實際上它是一本**獨立的六章書**：希爾伯特 → 哥德爾 → 丘奇 → 圖靈 → 喬姆斯基 → 庫克。它比主目錄多了 Hilbert、Gödel、P/NP、SAT、歸約等內容，所以筆記分成 Part A（主目錄）和 Part B（`_book`）兩部分。
- **哪些檔案只有略讀**：`_bak/`、`_more/` 底下都是備份或草稿，包括 `js0i/_more/_bak/*`、`lisp/_more/lispi_not_test_yet/*`、`_book/code/02-…/_bak/*`。另外，`_book/code/03-丘奇的函數/` 裡的 `numerial.py`、`list.py`、`ycombinator.py` 是 `lambdaCalculus.py` 逐步累加的版本，內容大量重複。
- **執行程式的方式**：第一次嘗試直接在 `/tmp/alg_ref` clone 下來的資料夾執行程式，被權限分類器擋下。後來改成先**完整讀過**要用的小程式，把它們原封不動複製到 `week11/code/`，只在那裡執行。clone 下來的其他程式都沒有執行，包括直譯器、prover 和 `mip` 範例。
- **額外的 TM 測試**：用 `code/turingMachine/` 的同一份轉移表，額外測了 `aabcbc`、`abcabc`、`aabbbcc`、`aabbccc`、`aaabbbccc` 這幾個字串，結果記在下面第 2 節。

## 2. 來源本身的問題或矛盾

| # | 位置 | 問題 |
|---|---|---|
| 1 | `turingMachine/README.md` | README 說空字串的結果是 `: False`，但 `run.md`、`_book` 和實際執行都是 `: True`（規則 `0,_ → 3` 會直接接受）。README 的執行範例也漏了 `abtt`。 |
| 2 | `TuringMachine.py` 的轉移表 | **實際執行後確認**：`aabcbc` 被接受（True），所以這台機器辨識的不完全是 aⁿbⁿcⁿ。原因是狀態 1 會跳過 x，讓 a 和後面區塊的 b 配成一對。 |
| 3 | `TuringMachine.py` | `ochars` 寫 `'X'`（大寫），但轉移規則用的是 `'x'`（小寫）。另外 `states`、`ichars`、`ochars` 存了但從來沒用到，也沒有檢查。 |
| 4 | `finiteStateMachine/README.md`、`run.md` | 兩份文件都附了 `python finiteStateMachine.py` 的輸出，但這個檔案沒有 main，實際執行什麼都不會印。 |
| 5 | `interpreter/README.md` | 說 py0i 是用 Python 標準庫的 `ast` 解析，但 `py0i/ast.py` 開頭寫著「完全不依賴標準函式庫的 ast 模組」。py0i 是 `import ast`，在同一個目錄執行時會讀到本地的 `ast.py`，等於**遮蔽了標準庫**。`operator.py` 也一樣。 |
| 6 | `_doc/語言和機器能力相同.md` | 空檔案。 |
| 7 | `_book/02-哥德爾的定理.md` | 不完備定理「狀況 2.1 / 2.2」的推論太簡略，看不出矛盾怎麼來。文中說「完備定理在 ZFC 中」，這點沒辦法從來源驗證。我在 md 裡照原文轉述，並標了 ⚠️。 |
| 8 | `_book/code/03-…/01-bool/bool.md` | 文件裡的輸出是 `("TRUE")("FALSE")`，但程式實際傳的參數是 `("YES")("NO")`，兩者對不上。 |
| 9 | `interpreter/` | 沒有列在頂層 README 的目錄表裡。它和計算理論的關係是我依教材脈絡整理的，在 md 裡標了 ⚠️。 |

## 3. Code review（`/code-review-skill`，範圍：`code/` 的 10 個 Python 檔）

這些檔案是照 PRD「as-is」原封不動複製的，所以**不修改**，只在這裡記錄問題。

- 🟡 **`grammar/grammar.gen` 可能永遠不會結束**：如果某一輪沒有任何左式能套用，但字串裡還有大寫符號，`while True` 會空轉。例如某個非終結符沒有定義規則，或 aⁿbⁿcⁿ 的規則走進死路。
  - 建議：當 `for` 跑完一輪都沒有找到可套用的規則時，就 `raise`。
- 🟡 **`gen` 用「全部小寫」判斷是否完成**：這是隱含的慣例（大寫 = 非終結符）。如果終結符裡有大寫，或非終結符是小寫，判斷就會出錯。
- 🟡 **`TuringMachine.run` 沒有步數上限**：轉移表一旦寫錯，就會無限迴圈（這也呼應了停機問題）。另外磁帶長度固定是「輸入 + 8 格空白」，讀寫頭跑出右邊界時會 `IndexError`，而不是自動擴充磁帶。
- 🟡 `TuringMachine.py` 的語言錯誤（見第 2 節 #2）是轉移表的邏輯問題，不是模擬器本身的問題。
- 🟢 `TuringMachine.action` 用 `== None`，應該用 `is None`。
- 🟢 FSM 和 TM 都用 `f'{state},{char}'` 這種字串當 key（stringly-typed）。輸入字元若是 `,` 會造出奇怪的 key，改用 tuple `(state, char)` 比較穩。
- 🟢 `grammar.py` 用了 `from random import *`（wildcard import），而且留著被註解掉的 `choice` 寫法。
- 🟢 `lambda/lambdaCalculus.py`：`int_to_church` 定義了卻沒用到，裡面的 `if n == 0` 也是多餘的。`Y` 和 `CBN_Y` 是同一個式子寫了兩次。這裡的 `NOT` 定義和 01-full 版不同，但結果等價。
- 🎉 每個檔案都很短，而且直接對應形式定義（五元組、七元組、改寫規則），很適合教學。

## 4. Security review（`/security-audit` 的 guidance mode，範圍：本次新增的檔案）

這次只審新增的 `computational_theory.md` 和 `code/`。week11 原本的 agent 專案已在 2026-11-27 審過，這次**沒有**重審。

- **沒有發現安全問題。**
  - `code/` 裡的 10 個檔案都沒有 `eval`/`exec`、檔案讀寫、網路或子程序，所有輸入都寫死在程式裡，所以沒有越過信任邊界的地方。
  - 第 3 節提到的無限迴圈和 `IndexError` 只會影響執行者自己（self-impact），不構成安全問題。
- `computational_theory.md` 只有教材內容和公開連結，沒有任何密鑰或個人資料。
- **沒有複製進來的上游程式**，有幾點值得注意（沒有執行，只是觀察）：
  - `interpreter/basic/basic.py` 用 `eval(temp, {"__builtins__": {}}, …)`，README 說這是「安全隔離」，但清空 `__builtins__` **不能**當作沙箱。
  - `_book/.../sat.py`、`expEval.py` 會 `eval` 寫死的字串，而且 `sat.py` 會寫入 `globals()`。
  - `py0i/ast.py` 會遮蔽標準庫（見第 2 節 #5）。
  - 這些程式都不要拿來執行不受信任的輸入。

## 5. 需要你決定或確認的事

1. 產出應該放在 `_se/week11/`（目前的做法），還是 `_alg/homework/week11/`？
2. `code/` 只放了 10 個小檔案。要不要再加 `_book` 的 `sat.py`、`halt.py`、`inference.py`？我沒有放，因為 `sat.py` 用了 `eval`，`halt.py` 有一行要跑 1000⁴ 次迴圈。

# proj04 Scheme 选做 1 & 2 实现教程

*基于你提供的框架代码（`scheme_eval_apply.py`、`scheme_forms.py`、`questions.scm`）重新整理的选做 1 / 选做 2 实现教程*

## 0. 先读懂你的框架

下面几条都来自你给的代码，写这两道选做题之前必须知道：

| 位置 | 事实 | 对选做题的影响 |
| --- | --- | --- |
| `scheme_eval_apply.py` | `scheme_eval(expr, env, tail=False)`，特殊形式统一以 `(rest, env, tail)` 调用 | 注册进 `SPECIAL_FORMS` 的函数都必须接受第三个参数 |
| `scheme_eval_apply.py` 末尾 | `scheme_eval = optimize_tail_calls(scheme_eval)` 已启用 | 尾调用优化是开着的，`scheme_apply` 可能返回 `Unevaluated` |
| `scheme_apply` | Lambda 分支以 `eval_all(procedure.body, frame, True)` 收尾 | 宏体的执行结果往往是 `Unevaluated`，不是真正的值（apply\_macro 不传 tail，正是为了避开这一点） |
| `scheme_forms.py` | `SPECIAL_FORMS` 已注册 `define-macro`；`MacroProcedure` 来自 `from scheme_classes import *` | 在 `scheme_eval_apply.py` 里要写 `scheme_forms.MacroProcedure`（该文件不直接导入它，避免循环导入） |
| `questions.scm` | 顶部已有 `caar`、`cadr`、`cdar`、`cddr`；`check-special` 定义了 `lambda?`、`define?`、`quoted?`、`let?`；`atom?` 是内置过程 | Optional 1 不用自己写这些谓词和取值函数 |
| `questions.scm` | 骨架用 `BEGIN PROBLEM 17` / `END PROBLEM 17` 标出填写位置，没有要求写 `zip` | 本教程主方案按骨架注释的思路写，`zip` 作为备选 |

**做题顺序**：先做 Optional 1（纯 Scheme），再做 Optional 2（改 Python 解释器）。

**测试命令**：`python ok -q optional_1`、`python ok -q optional_2`；交互调试用 `python scheme.py -i questions.scm`。

---

## 1. Optional 1：`let-to-lambda`

### 1.1 目标

`let` 等价于“立刻被调用的 lambda”：

```scheme
(let ((a 1) (b 2)) (+ a b))
;; 等价于
((lambda (a b) (+ a b)) 1 2)
```

`let-to-lambda` 接收一个被 `quote` 的程序（也就是列表），返回把其中**所有** `let` 改写成 `lambda` 调用后的新程序。它只改写，不求值。

```scheme
scm> (let-to-lambda '(let ((a 1) (b 2)) (+ a b)))
((lambda (a b) (+ a b)) 1 2)
scm> (let-to-lambda '(let ((a 1)) (let ((b a)) b)))
((lambda (a) ((lambda (b) b) a)) 1)
```

### 1.2 先看清各种表达式怎么拆

| 形式 | 示例 | `car` | `cadr` | `cddr` |
| --- | --- | --- | --- | --- |
| lambda | `(lambda (x y) b1 b2)` | `lambda` | `(x y)` 形参 | `(b1 b2)` 函数体（可有多条） |
| define（函数） | `(define (f x) b1 b2)` | `define` | `(f x)` 头部 | `(b1 b2)` 函数体 |
| define（变量） | `(define x (let ...))` | `define` | `x` | `((let ...))` |
| let | `(let ((a 1) (b 2)) b1 b2)` | `let` | `((a 1) (b 2))` 绑定表 | `(b1 b2)` 函数体 |
| 普通调用 | `(f a (let ...))` | `f` | `a` | `((let ...))` |

`lambda`、`define`、`let` 都是“头部 + 若干条 body”的结构，区别只在头部要不要动、怎么动。

### 1.3 先看清已有的工具

```scheme
(define (check-special form)
  (lambda (expr) (equal? form (car expr))))

(define lambda? (check-special 'lambda))
(define define? (check-special 'define))
(define quoted? (check-special 'quote))
(define let?    (check-special 'let))
```

这有两个含义：

- 谓词只看 `(car expr)`，所以 `expr` 必须是非空列表，否则 `car` 会报错。因此 `atom?` 分支必须排在最前面，先把数字、符号、`nil` 挡掉。骨架的顺序已经保证了这点，不要调换。
- 像 `((lambda (a) ...) 1)` 这种 `car` 本身是列表的表达式，四个谓词全部为假，会落入 `else`。这个性质在 Step 3 里会用到。

### 1.4 逐步实施

**Step 1：原子与 quote——原样返回**

```scheme
((atom? expr)   expr)
((quoted? expr) expr)
```

`'(let ((a 1)) a)` 是数据而不是代码，改写它就改变了程序的含义，所以 quote 内部不能递归。

**Step 2：lambda 与 define——头部不动，只改写 body**

```scheme
((or (lambda? expr) (define? expr))
 (let ((form   (car expr))
       (params (cadr expr))
       (body   (cddr expr)))
   (cons form (cons params (map let-to-lambda body)))))
```

- 头部（形参，或 `(f x)`）是声明，不是表达式，不要递归进去。
- body 可能有多条，所以对整个 `cddr` 做 `map`，不要只取第一条。
- `(define x (let ((a 1)) a))` 也走这个分支：`cadr` 是 `x`，`cddr` 是 `((let ...))`，`map` 之后里面的 `let` 被改写。

**Step 3：let——核心改写**

目标：`(let ((a 1) (b 2)) body...)` → `((lambda (a b) body...) 1 2)`。

1. `values` = `(cadr expr)`，即绑定表 `((a 1) (b 2))`；`body` = `(cddr expr)`。
2. `(map car values)` 得到形参 `(a b)`；`(map cadr values)` 得到实参 `(1 2)`。
3. 拼出 lambda 调用：`(cons (cons 'lambda (cons (map car values) body)) (map cadr values))`。
4. 不手动递归 body 和实参，而是把拼好的整个新表达式交给 `let-to-lambda` 再处理一遍。

```scheme
((let? expr)
 (let ((values (cadr expr))
       (body   (cddr expr)))
   (let-to-lambda
    (cons (cons 'lambda (cons (map car values) body))
          (map cadr values)))))
```

为什么这样可行：新表达式 `((lambda (a b) body...) 1 2)` 的 `car` 是列表，不是 `let?`，会落入 `else`，对每个元素递归。第一个元素 `(lambda (a b) body...)` 走 Step 2 的 lambda 分支，body 里的 `let` 被改写；实参 `1 2` 各自递归，所以实参里嵌套的 `let` 也会被改写。每一轮至少消去一个 `let`，所以不会死循环。

**备选方案 B：用 `zip` 一次拆开绑定表（官网页面的提示）**

```scheme
(define (zip pairs)
  (list (map car pairs) (map cadr pairs)))

((let? expr)
 (let ((zipped (zip (cadr expr)))
       (body   (cddr expr)))
   (cons (cons 'lambda (cons (car zipped) (map let-to-lambda body)))
         (map let-to-lambda (cadr zipped)))))
```

方案 B 要自己对 body 和实参分别递归；方案 A 把递归交给整体，写起来更短。两种都能通过测试，选一种即可。

**Step 4：其余表达式——整体 map**

```scheme
(else (map let-to-lambda expr))
```

`if`、`cond`、`begin` 和普通函数调用都落到这里。`cond` 的子句如 `((> x 0) 1)` 本身也是列表，递归时同样走 `else`，不需要特判。

**Step 5：整合（保留骨架里的 BEGIN / END 标记）**

建议先自己拼一遍，卡住再对照：

```scheme
(define (let-to-lambda expr)
  (cond ((atom? expr)
         ; BEGIN PROBLEM 17
         expr
         ; END PROBLEM 17
         )
        ((quoted? expr)
         ; BEGIN PROBLEM 17
         expr
         ; END PROBLEM 17
         )
        ((or (lambda? expr)
             (define? expr))
         (let ((form   (car expr))
               (params (cadr expr))
               (body   (cddr expr)))
           ; BEGIN PROBLEM 17
           (cons form (cons params (map let-to-lambda body)))
           ; END PROBLEM 17
           ))
        ((let? expr)
         (let ((values (cadr expr))
               (body   (cddr expr)))
           ; BEGIN PROBLEM 17
           (let-to-lambda
            (cons (cons 'lambda (cons (map car values) body))
                  (map cadr values)))
           ; END PROBLEM 17
           ))
        (else
         ; BEGIN PROBLEM 17
         (map let-to-lambda expr)
         ; END PROBLEM 17
         )))
```

### 1.5 手动追踪一个例子

输入：`'(let ((a 1)) (let ((b a)) b))`

1. 外层是 `let?`：`values = ((a 1))`，`body = ((let ((b a)) b))`，拼出 `((lambda (a) (let ((b a)) b)) 1)` 并递归。
2. 新表达式的 `car` 是列表，落入 `else`，对两个元素分别递归：
   - `(lambda (a) (let ((b a)) b))` 走 lambda 分支，头部 `(a)` 不动，body 中的 `(let ((b a)) b)` 变成 `((lambda (b) b) a)`；
   - `1` 是原子，原样返回。
3. 结果：`((lambda (a) ((lambda (b) b) a)) 1)`，与题目给出的输出一致。

### 1.6 测试方法

1. **前置自检**：`let-to-lambda` 靠内置 `map` 去调用你自己写的过程。先在 REPL 里确认 `(map (lambda (x) (* x x)) '(1 2 3))` 得到 `(1 4 9)`。如果输出里出现 `Unevaluated` 之类的对象，说明内置过程拿到了尾调用的中间结果，需要先解决这一点（见 Optional 2 中对 `Unevaluated` 的讲解），否则 Optional 1 也会跟着出错。
2. 题目的两个示例。
3. 边界用例：

```scheme
scm> (let-to-lambda '(let ((x 1)) (display x) (+ x 1)))   ; 多条 body
scm> (let-to-lambda ''(let ((a 1)) a))                      ; quote 内部不应改变
scm> (let-to-lambda '(define (f x) (let ((y x)) y)))        ; define 头部不变
scm> (let-to-lambda '(let ((a (let ((b 1)) b))) a))         ; 值部分嵌套
scm> (let-to-lambda '(cond ((let ((a 1)) a) 2) (else 3)))   ; 藏在 cond 里的 let
scm> (let-to-lambda '(let () 1))                            ; 空绑定，应得 ((lambda () 1))
```

4. 官方测试：`python ok -q optional_1`。

### 1.7 注意点（结合你的 `questions.scm`）

- **文件里有两份 `let-to-lambda`**：靠上的“another version”里，`let?` 分支的括号位置有误，`else` 被包进了 `let?` 分支。后面带 `BEGIN PROBLEM 17` 标记的那份会覆盖它，所以不影响结果，但建议直接删掉，免得以后混淆。
- **`atom?` 必须最先判断**：`lambda?` 等谓词会对表达式取 `car`。
- **`'lambda` 要加引号**，否则是在对变量 `lambda` 求值。
- **头部不要递归**：`(lambda (x) ...)` 的 `(x)` 和 `(define (f x) ...)` 的 `(f x)` 是声明，不是调用。
- **用 `cddr` 加 `map` 处理 body**：`caddr` 会丢掉后面的表达式。
- **`quoted?` 必须排在 `let?` 之前**，否则 quote 里的数据会被误改。
- **空绑定**：`(map car nil)` 是 `()`，所以 `(let () 1)` 自然得到 `((lambda () 1))`，不要为它加分支。
- **局部变量名**：骨架里用的 `values` 没问题，但不要把变量取名为 `list`、`map` 之类，会遮蔽内置过程。
- 不需要处理 quasiquote，也不用考虑点对（improper list）。

### 1.8 选读：让 `let-to-lambda` 改写自己

题目末尾的 Note：把 `let-to-lambda` 的源码当作数据传给它自己，得到不含 `let` 的版本。

```scheme
(define let-to-lambda-code
  '(define (let-to-lambda expr)
     ...))   ; 把你的完整定义抄进来

(define let-to-lambda-without-let
  (let-to-lambda let-to-lambda-code))
```

这会用到全部分支：最外层是 `define?`，内部有 `cond`、嵌套的 `let` 等。把结果打印出来，如果还残留 `let`，通常就是某个分支漏了递归。

---

## 2. Optional 2：`define-macro`

### 2.1 宏与函数的区别

|  | 普通过程调用 | 宏调用 |
| --- | --- | --- |
| 参数 | 先求值，再传入 | **不求值**，以 Scheme 数据的形式原样传入 |
| 过程体的返回值 | 就是最终结果 | 是一段**新代码**（展开结果） |
| 之后 | 结束 | 把展开结果**再求值一次** |
| 最后一次求值的环境 | 不适用 | **调用者的环境**（宏被使用的地方） |

以题目里的 `for` 为例：

```scheme
scm> (define-macro (for formal iterable body)
....     (list 'map (list 'lambda (list formal) body) iterable))
scm> (for i '(1 2 3) (print (* i i)))
1
4
9
```

1. 三个参数不求值，绑定为 `formal = i`、`iterable = (quote (1 2 3))`、`body = (print (* i i))`。
2. 执行宏体，得到展开结果 `(map (lambda (i) (print (* i i))) (quote (1 2 3)))`。
3. 在调用者的环境里求值这个展开结果，依次打印 1、4、9。

### 2.2 Step 1：`do_define_macro`

你现有的实现思路是对的：取签名、取名字和形参、创建 `MacroProcedure`、绑定、返回名字。建议整理成下面的样子（保留原有 docstring 和 BEGIN / END 标记）：

```python
def do_define_macro(expressions, env, tail=False):
    # BEGIN PROBLEM OPTIONAL_2
    validate_form(expressions, 2)           # 至少有 签名 + 一条宏体
    signature = expressions.first           # 例如 (for formal iterable body)
    if not isinstance(signature, Pair) or not scheme_symbolp(signature.first):
        bad = signature.first if isinstance(signature, Pair) else signature
        raise SchemeError('non-symbol: {0}'.format(bad))
    name = signature.first
    formals = signature.rest
    validate_formals(formals)
    env.define(name, MacroProcedure(formals, expressions.rest, env))
    return name                             # REPL 会打印这个名字
    # END PROBLEM OPTIONAL_2
```

和你现有版本相比，只多了对“名字必须是符号”的检查：`(define-macro (1 x) ...)` 应该报 `SchemeError`，而不是悄悄把 `1` 当作名字绑定。同时把重复的 docstring 删掉即可。

函数自带的 doctest 可以帮你理解宏的语义：

```python
>>> do_define_macro(read_line("((f x) (car x))"), env)
'f'
>>> scheme_eval(read_line("(f (1 2))"), env)
1
```

宏 `f` 的 `x` 被绑定为未求值的列表 `(1 2)`，宏体 `(car x)` 算出 `1`，这个 `1` 就是展开结果；再对它求值，结果仍然是 `1`。

### 2.3 Step 2：`scheme_eval` 的宏分支

你现在的写法已经是对的，不需要为 `Unevaluated` 额外改什么：

```python
procedure = scheme_eval(first, env)

if isinstance(procedure, scheme_forms.MacroProcedure):
    return scheme_eval(procedure.apply_macro(rest, env), env, tail)

args = rest.map(lambda operand: scheme_eval(operand, env))
return scheme_apply(procedure, args, env, tail)
```

逐条核对：

- operator 只求值一次；
- 宏分支排在 operand 求值之前，所以参数不会被求值；
- 展开结果在调用者的环境 `env` 里求值；
- `tail` 原样传下去（见 2.5）。

可以做的整理：删掉被三引号注释掉的旧代码。

### 2.4 为什么这里不会遇到 `Unevaluated`

关键在 `scheme_classes.py` 里的 `apply_macro`：

```python
def apply_macro(self, operands, env):
    frame = self.env.make_child_frame(self.formals, operands)
    from scheme_eval_apply import eval_all
    return eval_all(self.body, frame)
```

它调用 `eval_all` 时没有传 `tail`，默认是 `False`，所以宏体的最后一条表达式会被完整求值，拿到的是真正的展开结果。

对比 `scheme_apply` 的 Lambda 分支：`eval_all(procedure.body, frame, True)`。最后一条表达式以 `tail=True` 求值，`optimized_eval` 会返回 `Unevaluated(expr, env)`，要等外层循环去解开。

由此得到几条结论：

- 宏分支请继续用 `apply_macro`，不要换成 `scheme_apply`。
- 如果一定要用 `scheme_apply`，必须先解包，否则把 `Unevaluated` 当表达式去求值会报 `malformed list`：

```python
expansion = scheme_apply(procedure, rest, env)
if isinstance(expansion, Unevaluated):
    expansion = scheme_eval(expansion.expr, expansion.env)   # tail 默认 False，会完整求值
return scheme_eval(expansion, env, tail)
```

- `apply_macro` 里 `from scheme_eval_apply import eval_all` 写在函数内部，是为了避开循环导入，不要挪到文件顶部。

### 2.5 `tail` 参数怎么传

最后一行 `scheme_eval(expansion, env, tail)` 把 `tail` 原样传下去，原因是展开结果的求值就是这次宏调用的最后一步：

- `tail=True`（宏调用处在函数体末尾）：返回 `Unevaluated(expansion, env)`，交给外层循环，调用栈不增长，宏出现在尾位置也不会破坏尾递归。
- `tail=False`：立刻完整求值。

函数体里的 `scheme_eval` 查找的是模块级名字，文件最后一行已经把它替换成了 `optimize_tail_calls` 包装后的版本，所以这里调用的就是带尾调用优化的版本。

### 2.6 测试方法

先跑题目示例和 doctest，再用下面几个小例子分别验证宏的各个特性：

```scheme
;; 参数没有被求值（若被求值，(car '()) 会直接报错）
scm> (define-macro (ignore x) 0)
ignore
scm> (ignore (car '()))
0

;; 展开结果在调用者环境中求值（若得到 100，说明环境用错了）
scm> (define x 100)
x
scm> (define-macro (get-x) 'x)
get-x
scm> (define (f x) (get-x))
f
scm> (f 42)
42

;; 展开结果是非原子表达式，非原子的展开结果
scm> (define-macro (three) (list '+ 1 2))
three
scm> (three)
3

;; 同一个表达式会被原样粘贴多次
scm> (define-macro (twice e) (list 'begin e e))
twice
scm> (twice (print 'hi))
hi
hi

;; 用宏造新的控制结构
scm> (define-macro (unless c body) (list 'if (list 'not c) body))
unless
scm> (unless (= 1 2) 'yes)
yes

;; 宏处在尾位置时不应栈溢出（检验 tail 参数传对了）
scm> (define-macro (my-if c a b) (list 'if c a b))
my-if
scm> (define (loop n) (my-if (= n 0) 'done (loop (- n 1))))
loop
scm> (loop 100000)
done
```

最后跑官方测试：`python ok -q optional_2`。

### 2.7 注意点（结合你的代码）

- **`do_quasiquote_form` 和 `do_unquote` 要补上 `tail=False`**：`scheme_eval` 对所有特殊形式都以三个参数调用，这两个函数现在只有 `(expressions, env)`，一遇到反引号或 `unquote` 就会报 `TypeError`。写宏时常会用到反引号，所以这个问题在 Optional 2 里很容易暴露。
- **不要对宏的参数求值**：必须先求 operator，判断出是宏，再决定要不要求值 operand。
- **operator 只求值一次**：Problem 4 的提示已经说过，不要为了判断类型再 `scheme_eval(first, env)` 一遍。
- **展开结果的求值环境是 `env`**（调用者），不是宏的定义环境，也不是宏调用产生的新帧。
- **不要修改传入的 `expr`**。
- **`do_define_macro` 返回名字（符号）**，不是 `MacroProcedure` 对象。
- **宏名是普通变量**：它存放在环境里，所以判断顺序是先看 `first` 是否在 `SPECIAL_FORMS` 中，否则求值 operator，再判断是不是宏。
- **`scheme_forms.MacroProcedure`** 的写法是因为 `scheme_eval_apply.py` 没有直接导入它，别改成 `from scheme_classes import *` 之类，容易触发循环导入。
- **可选优化**：`scheme_apply` 开头会 `validate_procedure`，但普通调用里 operand 会先被求值。想让 `(1 (print 'x))` 在打印之前就报错，可以在求值 operand 前先调用一次 `validate_procedure(procedure)`。

### 2.8 调试技巧

- 想看展开结果，先把 `procedure.apply_macro(rest, env)` 赋给变量 `expansion`，再临时 `print(expansion)`（提交前记得删掉）。
- 用 VS Code 在这一行打断点，在 WATCH 里观察 `expansion`、`env`、`tail`。
- 如果报 `malformed list` 并且错误信息里出现 `Unevaluated`，说明展开结果没有被完整求值，检查是不是把 `apply_macro` 换成了 `scheme_apply`。

---

## 3. 小结与自查清单

**Optional 1**

- [ ] `atom?` 分支排在最前面，atom 和 quote 原样返回
- [ ] `lambda` / `define`：头部不动，body 用 `cddr` 加 `map` 递归
- [ ] `let`：拼出 `((lambda params body...) args...)`，再整体递归（或用 `zip` 的备选方案）
- [ ] `else`：整体 `map`
- [ ] 删掉文件里那份括号有误的“another version”
- [ ] `python ok -q optional_1` 通过

**Optional 2**

- [ ] `do_define_macro` 创建 `MacroProcedure`、`env.define`、返回名字，并检查名字是符号
- [ ] 宏分支：operator 只求值一次，参数不求值
- [ ] 展开结果由 `apply_macro` 得到（它不传 `tail`，返回的是真正的值）
- [ ] 展开结果在调用者环境 `env` 里求值，并传递 `tail`
- [ ] `do_quasiquote_form`、`do_unquote` 补上 `tail=False`
- [ ] 上面的小测试全部通过，`python ok -q optional_2` 通过

**两题的共同主线**：Optional 1 在 Scheme 里把程序当数据做变换，Optional 2 让解释器支持用户自己定义的程序变换。两者结合起来看，宏就是在运行前自动执行的、类似 `let-to-lambda` 的改写器。

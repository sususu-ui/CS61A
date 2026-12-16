# SICP Project 4：Optional 1 & Optional 2 完整教学文档

**逐步实施指南｜核心原理｜代码实现｜测试与常见错误**

------------------------------------------------------------------------

## 一、两个 Optional 的整体关系

  ----------------------------------------------------------------------------
  任务                    核心概念                要解决的问题
  ----------------------- ----------------------- ----------------------------
  Optional 1              Syntactic               如何把 `let` 转换成等价的
                          Sugar（语法糖）         `lambda` 应用？

  Optional 2              Macro（宏）             如何保留原始参数、生成新的
                                                  Scheme 表达式，再执行它？
  ----------------------------------------------------------------------------

-   **Optional 1** 是表达式的结构转换：不执行表达式，只把 `let`
    改写为等价的 `lambda` 应用。
-   **Optional 2**
    是求值流程的改变：宏接收未求值的原始表达式，生成新表达式，再由解释器求值。

推荐顺序：先完成 Optional 1；再理解普通函数与宏的求值差异；实现
`do_define_macro`；最后修改 `scheme_eval`。

------------------------------------------------------------------------

# Part I：Optional 1 --- Let Is Sugar

## 二、理解 `let` 与 `lambda` 的关系

`let` 可以用 `lambda` 表达式实现。

``` scheme
(let ((x 3)
      (y 4))
  (+ x y))
```

等价于：

``` scheme
((lambda (x y)
   (+ x y))
 3 4)
```

`lambda` 创建一个接收两个参数的过程。调用时，`3`、`4` 分别绑定给
`x`、`y`，然后在新环境中执行 `(+ x y)`，结果为 `7`。

Optional 1 不要求执行表达式，而是要求**构造等价的新表达式**。

## 三、转换函数需要处理的五种情况

题目要求实现：

``` scheme
(let-to-lambda expr)
```

输入一个 Scheme 表达式，返回一个将其中 `let` 转换为 `lambda`
的新表达式。

### 第 1 步：原子表达式直接返回

例如 `x`、`3`、`#t`：

``` scheme
((atom? expr)
 expr)
```

原子表达式没有需要递归处理的子表达式。

### 第 2 步：遇到 `quote`，原样保留

例如：

``` scheme
'(let ((x 3)) x)
```

这里的 `let`
只是被引用的数据，并不是需要执行的语法。如果转换它，就改变了原本的数据内容。

``` scheme
((quoted? expr)
 expr)
```

**注意：递归处理程序时，不代表所有嵌套列表都应该被修改。必须尊重 Scheme
表达式本身的语义。**

### 第 3 步：遇到 `lambda` 或 `define`，保留头部结构，递归处理函数体

例如：

``` scheme
(lambda (x)
  (let ((y 3))
    (+ x y)))
```

转换后：

``` scheme
(lambda (x)
  ((lambda (y) (+ x y)) 3))
```

不能把整个表达式直接当作普通列表处理，因为 `(x)`
是形参列表，不是需要转换的普通表达式。

``` scheme
((or (lambda? expr)
     (define? expr))
 (let ((form   (car expr))
       (params (cadr expr))
       (body   (cddr expr)))
   (cons form
         (cons params
               (map let-to-lambda body))))
```

  变量       含义
  ---------- ---------------------------
  `form`     表达式头部，例如 `lambda`
  `params`   参数或定义目标
  `body`     函数体或定义内容

使用 `(map let-to-lambda body)`
是因为函数体可能包含多个表达式，需要逐个转换。不能直接对整个 `expr` 使用
`map`，否则会把形参列表也递归处理。

### 第 4 步：遇到 `let`，转换为 `lambda` application

原始表达式：

``` scheme
(let ((x 3)
      (y 4))
  (+ x y))
```

先提取：

``` scheme
values = ((x 3) (y 4))
body   = ((+ x y))
```

提取变量名：

``` scheme
(map car values)   ; => (x y)
```

提取绑定值：

``` scheme
(map cadr values)  ; => (3 4)
```

构造结果：

``` scheme
((lambda (x y)
   (+ x y))
 3 4)
```

对应代码：

``` scheme
((let? expr)
 (let ((values (cadr expr))
       (body   (cddr expr)))
   (let-to-lambda
    (cons
     (cons 'lambda
           (cons (map car values) body))
     (map cadr values))))
```

逐层理解：

1.  `(map car values)` 提取每个绑定中的变量名。
2.  `(map cadr values)` 提取每个绑定中的值。
3.  `(cons 'lambda ...)` 构造 `lambda` 表达式。
4.  外层 `cons` 把绑定值作为实参接到过程后面。
5.  再次调用 `let-to-lambda`，继续处理嵌套 `let`。

例如：

``` scheme
(let ((x 1))
  (let ((y 2))
    (+ x y)))
```

第一次转换后，内部仍然有一个 `let`，所以必须继续递归。

### 第 5 步：其他普通表达式，递归处理每一个元素

例如：

``` scheme
(+ 1
   (let ((x 3))
     x))
```

最外层不是特殊情况，因此把它当作普通列表，递归处理每个元素：

``` scheme
(else
 (map let-to-lambda expr))
```

这样内部的 `let` 就会被找到并转换。

## 四、Optional 1 完整参考实现

``` scheme
(define (let-to-lambda expr)
  (cond ((atom? expr)
         ;; Atomic expressions do not need to be transformed.
         expr)

        ((quoted? expr)
         ;; Quoted expressions represent data, so leave them unchanged.
         expr)

        ((or (lambda? expr)
             (define? expr))
         (let ((form   (car expr))
               (params (cadr expr))
               (body   (cddr expr)))
           ;; Preserve the original form and parameters.
           ;; Recursively transform each expression in the body.
           (cons form
                 (cons params
                       (map let-to-lambda body))))

        ((let? expr)
         (let ((values (cadr expr))
               (body   (cddr expr)))
           ;; Extract variable names from the bindings.
           ;; Convert the let expression into a lambda application.
           ;; Recursively transform the resulting expression.
           (let-to-lambda
            (cons
             (cons 'lambda
                   (cons (map car values) body))
             (map cadr values))))

        (else
         ;; Recursively transform every element of a general expression.
         (map let-to-lambda expr))))
```

注意：此实现沿用题目提供的
`atom?`、`quoted?`、`lambda?`、`define?`、`let?`
辅助函数。请确认它们在题目代码中已经存在。

## 五、Optional 1 测试与注意点

依次测试：

``` scheme
scm> (let-to-lambda 'x)
x

scm> (let-to-lambda '(let ((x 3)) x))
((lambda (x) x) 3)

scm> (let-to-lambda '(let ((x 3) (y 4)) (+ x y)))
((lambda (x y) (+ x y)) 3 4)

scm> (let-to-lambda '(let ((x 1)) (let ((y 2)) (+ x y))))
((lambda (x) ((lambda (y) (+ x y)) 2)) 1)

scm> (let-to-lambda '(quote (let ((x 3)) x)))
(quote (let ((x 3)) x))
```

### Optional 1 容易出现的错误

  ---------------------------------------------------------------------------------
  错误                           原因                    正确思路
  ------------------------------ ----------------------- --------------------------
  把 `quote` 里面的 `let` 也转换 没有保护引用数据        `quoted?` 必须提前判断

  把 `lambda`                    没有区分形参与函数体    保留 `params`，只转换
  的参数列表也递归转换                                   `body`

  转换一次后停止                 忽略嵌套 `let`          构造结果后再次调用
                                                         `let-to-lambda`

  只提取变量名，没有提取绑定值   没有理解绑定结构        `map car` 和 `map cadr`
                                                         分别处理

  只处理                         递归不完整              最后使用
  `let`，不处理普通列表中的                              `map let-to-lambda expr`
  `let`                                                  
  ---------------------------------------------------------------------------------

**Optional 1 核心策略：**

1.  原子表达式：直接返回。
2.  引用表达式：直接返回。
3.  `lambda` / `define`：保留结构，只递归处理函数体。
4.  `let`：转换成 `lambda` 调用，再递归处理结果。
5.  其他列表：递归处理每一个元素。

这是一种典型的**语法树递归变换**。

------------------------------------------------------------------------

# Part II：Optional 2 --- Define-Macro

## 六、普通函数与宏的根本区别

普通函数调用会先求值参数，再把求值结果绑定给形参：

``` scheme
(define (f x)
  (+ x 2))

(f (+ 3 4))
```

执行过程：

1.  求值 `f`，得到一个函数。
2.  求值参数 `(+ 3 4)`，得到 `7`。
3.  将 `7` 绑定给 `x`。
4.  执行 `(+ x 2)`，返回 `9`。

**普通函数的参数在进入函数体之前就已经求值。**

宏则不同：

``` scheme
(define-macro (g x)
  (list '+ x 2))

(g (+ 3 4))
```

执行过程：

1.  求值 `g`，得到一个宏对象。
2.  不求值参数 `(+ 3 4)`。
3.  将原始表达式 `(+ 3 4)` 传给宏。
4.  宏执行 `(list '+ x 2)`，生成 `(+ (+ 3 4) 2)`。
5.  解释器再求值这个新表达式。
6.  返回 `9`。

  比较内容                 普通函数       宏
  ------------------------ -------------- ------------------------
  参数是否提前求值         是             否
  参数传入时的形式         求值后的值     原始 Scheme 表达式
  函数体 / 宏体的结果      普通计算结果   宏生成的 Scheme 表达式
  是否再次求值生成表达式   不需要         需要

**核心：宏先使用原始参数构造代码，再让解释器执行生成的代码。**

## 七、Optional 2 的两个修改位置

  -------------------------------------------------------------------------------
  文件                     修改位置                作用
  ------------------------ ----------------------- ------------------------------
  `scheme_forms.py`        `do_define_macro`       定义宏，并将宏对象绑定到环境

  `scheme_eval_apply.py`   `scheme_eval`           识别宏调用、展开宏并求值
                           普通组合式分支          

  `scheme_classes.py`      `MacroProcedure`        检查已有类及 `apply_macro`
                                                   接口，不要重复定义
  -------------------------------------------------------------------------------

## 八、第一步：实现 `do_define_macro`

宏定义：

``` scheme
(define-macro (g x)
  (list '+ x 2))
```

特殊形式处理函数收到的 `expressions` 相当于：

``` scheme
((g x)
 (list '+ x 2))
```

因此：

-   `expressions.first` 是签名 `(g x)`。
-   `expressions.rest` 是宏体。

### 1. 检查宏定义参数数量

``` python
validate_form(expressions, 2)
```

至少需要一个宏签名和一个宏体表达式。

### 2. 提取宏签名

``` python
target = expressions.first
name = target.first
formals = target.rest
```

对应：

``` text
name = g
formals = (x)
```

### 3. 检查形参是否合法

``` python
validate_formals(formals)
```

### 4. 创建 `MacroProcedure`

``` python
procedure = MacroProcedure(formals, expressions.rest, env)
```

它保存：

-   `formals`：宏的参数。
-   `expressions.rest`：宏体。
-   `env`：宏定义时的环境。

当前项目通常已经在 `scheme_classes.py` 中定义了 `MacroProcedure`，并提供
`apply_macro`。先检查已有实现，不要重复定义。

### 5. 绑定宏名字

``` python
env.define(name, procedure)
return name
```

### 6. 完整实现

在 `scheme_forms.py` 中找到 `do_define_macro`，将原来的空函数替换为：

``` python
def do_define_macro(expressions, env, tail=False):
    """Evaluate a define-macro form."""
    validate_form(expressions, 2)

    target = expressions.first

    if isinstance(target, Pair) and scheme_symbolp(target.first):
        name = target.first
        formals = target.rest

        validate_formals(formals)

        procedure = MacroProcedure(formals, expressions.rest, env)
        env.define(name, procedure)

        return name

    else:
        bad_target = target.first if isinstance(target, Pair) else target
        raise SchemeError("non-symbol: {0}".format(bad_target))
```

**为什么函数签名有 `tail=False`？**

你当前项目的特殊形式分发会把三个参数传给处理函数：

``` python
scheme_forms.SPECIAL_FORMS[first](rest, env, tail)
```

所以 `do_define_macro` 必须能够接收第三个参数。即使这里暂时不使用
`tail`，也不能删掉它。

还要确认 `scheme_forms.py` 能访问 `MacroProcedure`，例如文件顶部已有：

``` python
from scheme_classes import *
```

------------------------------------------------------------------------

## 九、第二步：理解 `scheme_eval` 原本的执行流程

你当前普通组合式分支大致如下：

``` python
procedure = scheme_eval(first, env)
args = rest.map(lambda operand: scheme_eval(operand, env))
return scheme_apply(procedure, args, env, tail)
```

例如 `(+ 2 3)`：

1.  求值 `first`，得到加法过程。
2.  求值 `rest` 中的参数，得到 `(2 3)`。
3.  调用 `scheme_apply`。

对于普通函数，这个过程正确；对于宏，这样做会提前求值参数。

## 十、第三步：必须在求值参数之前判断宏

假设：

``` scheme
(define-macro (g x)
  (list '+ x 2))
```

调用：

``` scheme
(g (+ 3 4))
```

如果先执行：

``` python
args = rest.map(lambda operand: scheme_eval(operand, env))
```

那么 `(+ 3 4)` 就会提前变成 `7`。宏收到的就不再是原始表达式。

正确顺序：

``` text
先求值 operator
       |
       v
判断是不是 MacroProcedure
       |
   +---+---+
   |       |
  是       否
   |       |
   v       v
传入原始参数  求值所有参数
   |       |
   v       v
宏展开      普通函数调用
   |
   v
求值宏生成的表达式
```

## 十一、第四步：修改 `scheme_eval`

打开 `scheme_eval_apply.py`，找到：

``` python
def scheme_eval(expr, env, tail=False):
```

在普通组合式分支中，把原来的代码：

``` python
else:
    procedure = scheme_eval(first, env)
    args = rest.map(lambda operand: scheme_eval(operand, env))
    return scheme_apply(procedure, args, env, tail)
```

替换成：

``` python
else:
    # BEGIN PROBLEM 3
    procedure = scheme_eval(first, env)

    if isinstance(procedure, scheme_forms.MacroProcedure):
        return scheme_eval(procedure.apply_macro(rest, env), env, tail)

    args = rest.map(lambda operand: scheme_eval(operand, env))
    return scheme_apply(procedure, args, env, tail)
    # END PROBLEM 3
```

这里沿用你的：

``` python
import scheme_forms
```

所以使用 `scheme_forms.MacroProcedure` 即可。如果你在文件中直接导入了
`MacroProcedure`，也可以直接写
`isinstance(procedure, MacroProcedure)`，但要确保导入方式一致。

### 逐行解释

**1. 求值 operator**

``` python
procedure = scheme_eval(first, env)
```

例如 `(g (+ 3 4))` 中，只求值 `g`，得到一个 `MacroProcedure` 对象。

**2. 判断是否为宏**

``` python
if isinstance(procedure, scheme_forms.MacroProcedure):
```

如果是宏，就进入专门的宏处理逻辑。

**3. 展开宏**

``` python
procedure.apply_macro(rest, env)
```

这里的 `rest` 是原始参数列表，例如 `(+ 3 4)`，它不会被提前求值。

**4. 求值宏生成的表达式**

``` python
return scheme_eval(procedure.apply_macro(rest, env), env, tail)
```

宏执行完以后，得到的只是一个表达式，不是最终计算结果，因此必须再次调用
`scheme_eval`。

这里使用调用者的 `env`，因为生成的表达式是在宏调用的位置执行的；同时传递
`tail`，保留当前的尾调用上下文。

**5. 普通函数照常处理**

``` python
args = rest.map(lambda operand: scheme_eval(operand, env))
return scheme_apply(procedure, args, env, tail)
```

如果不是宏，就沿用原本的普通函数调用流程。

------------------------------------------------------------------------

## 十二、完整追踪宏调用

``` scheme
(define-macro (g x)
  (list '+ x 2))

(g (+ 3 4))
```

逐步追踪：

1.  定义阶段：`do_define_macro` 提取 `name=g`、`formals=(x)` 和宏体。
2.  创建 `MacroProcedure(formals, body, env)`。
3.  执行 `env.define(name, procedure)`，把宏绑定到环境。
4.  调用阶段：`scheme_eval` 求值 `g`，得到 `MacroProcedure`。
5.  宏展开阶段：`apply_macro` 接收原始 operands，即
    `(+ 3 4)`，而不是数字 `7`。
6.  宏体生成表达式 `(+ (+ 3 4) 2)`。
7.  再次调用 `scheme_eval(generated_expression, caller_env, tail)`。
8.  最终结果为 `9`。

------------------------------------------------------------------------

# Part III：测试、调试与常见问题

## 十三、推荐的逐步实施清单

### 阶段 A：完成 Optional 1

-   [ ] 检查题目提供的
    `atom?`、`quoted?`、`lambda?`、`define?`、`let?`。
-   [ ] 按照五种情况编写 `let-to-lambda`。
-   [ ] 先测试原子表达式。
-   [ ] 测试简单 `let`。
-   [ ] 测试多个绑定。
-   [ ] 测试嵌套 `let`。
-   [ ] 测试 `quote`。
-   [ ] 运行 Optional 1 测试。

### 阶段 B：完成 Optional 2 的宏定义

-   [ ] 检查 `scheme_classes.py` 中是否已经有 `MacroProcedure`。
-   [ ] 确认它有 `apply_macro(operands, env)` 方法。
-   [ ] 检查 `scheme_forms.py` 是否能访问 `MacroProcedure`。
-   [ ] 实现 `do_define_macro`。
-   [ ] 确认函数签名保留 `tail=False`。
-   [ ] 确认 `SPECIAL_FORMS` 中已经注册 `define-macro`。

### 阶段 C：修改求值器

-   [ ] 打开 `scheme_eval_apply.py`。
-   [ ] 找到普通组合式分支。
-   [ ] 先求值 operator。
-   [ ] 判断 operator 是否为 `MacroProcedure`。
-   [ ] 如果是宏，传入原始 `rest`。
-   [ ] 再求值宏生成的表达式。
-   [ ] 如果不是宏，保持原来的参数求值和 `scheme_apply` 逻辑。

### 阶段 D：验证

-   [ ] 测试简单宏。
-   [ ] 测试宏参数中包含复杂表达式的情况。
-   [ ] 测试宏是否真的没有提前求值参数。
-   [ ] 运行 Optional 2 测试。
-   [ ] 最后运行项目整体测试。

## 十四、几个特别容易踩的坑

### 坑 1：把宏当作普通 `LambdaProcedure`

虽然 `MacroProcedure` 继承自
`LambdaProcedure`，但它们的调用语义不同。不能只按普通 `LambdaProcedure`
调用，否则宏参数会被提前求值。

应该优先判断：

``` python
isinstance(procedure, MacroProcedure)
```

### 坑 2：先求值参数，再判断宏

错误：

``` python
procedure = scheme_eval(first, env)
args = rest.map(lambda operand: scheme_eval(operand, env))

if isinstance(procedure, MacroProcedure):
    ...
```

执行 `if` 之前，参数已经被求值。

正确：

``` python
procedure = scheme_eval(first, env)

if isinstance(procedure, MacroProcedure):
    ...

args = rest.map(lambda operand: scheme_eval(operand, env))
```

### 坑 3：宏展开后忘记再次求值

错误：

``` python
return procedure.apply_macro(rest, env)
```

这只返回宏生成的表达式。

正确：

``` python
return scheme_eval(procedure.apply_macro(rest, env), env, tail)
```

### 坑 4：宏展开时使用错误的环境

不要使用：

``` python
return scheme_eval(procedure.apply_macro(rest, env), procedure.env, tail)
```

`procedure.env`
是宏定义时的环境；生成的表达式应该在宏调用者的环境中求值。

正确使用调用者的 `env`。

### 坑 5：丢失 `tail` 参数

你的项目已经加入尾调用优化。修改 `scheme_eval` 时，保留：

``` python
scheme_eval(..., env, tail)
scheme_apply(..., env, tail)
```

不要为了实现宏而随意删除 `tail`。

### 坑 6：误以为要自己实现 `MacroProcedure`

Optional 2 的重点通常不是从零编写
`MacroProcedure`，而是利用项目已经提供的类。先检查：

``` python
class MacroProcedure(LambdaProcedure):
    ...
```

尤其检查：

``` python
def apply_macro(self, operands, env):
    ...
```

如果已经存在，就不要重复定义。

### 坑 7：`do_define_macro` 的参数数量不匹配

如果特殊形式分发传入：

``` python
(rest, env, tail)
```

而函数定义仍然是：

``` python
def do_define_macro(expressions, env):
```

就可能出现：

``` text
TypeError: do_define_macro() takes 2 positional arguments but 3 were given
```

因此使用：

``` python
def do_define_macro(expressions, env, tail=False):
```

## 十五、最终代码位置速查

  -----------------------------------------------------------------------------
  文件                     位置                    要做什么
  ------------------------ ----------------------- ----------------------------
  `scheme_forms.py`        `do_define_macro`       创建并绑定 `MacroProcedure`

  `scheme_eval_apply.py`   `scheme_eval` 的        在参数求值之前识别宏
                           PROBLEM 3               

  `scheme_classes.py`      `MacroProcedure`        检查已有实现，不要重复创建

  `scheme_forms.py`        `SPECIAL_FORMS`         检查 `define-macro`
                                                   是否已经注册

  `scheme_eval_apply.py`   `optimize_tail_calls`   保留现有尾调用优化
  -----------------------------------------------------------------------------

建议测试命令：

``` bash
python ok -q optional_1
python ok -q optional_2
```

如果项目测试支持，也可以最后运行：

``` bash
python ok
```

------------------------------------------------------------------------

## 十六、最后要真正掌握的知识

### Optional 1：程序结构转换

输入：

``` scheme
(let ((x 3)) (+ x 2))
```

输出：

``` scheme
((lambda (x) (+ x 2)) 3)
```

我们没有执行程序，只是在修改程序的语法树。这叫作语法转换。

### Optional 2：宏展开

输入：

``` scheme
(g (+ 3 4))
```

宏先生成：

``` scheme
(+ (+ 3 4) 2)
```

然后解释器再执行生成的程序。这里不仅有程序结构转换，还有程序求值。

### 两个核心模型

**Optional 1：**

``` text
输入表达式
    |
    v
判断表达式类型
    |
    v
递归处理子表达式
    |
    v
遇到 let 就构造 lambda application
    |
    v
返回转换后的表达式
```

**Optional 2：**

``` text
输入宏调用
    |
    v
求值 operator
    |
    v
判断是否为 MacroProcedure
    |
    +------------------+
    |                  |
   是                  否
    |                  |
    v                  v
传入原始参数         求值参数
    |                  |
    v                  v
执行宏体             普通函数调用
    |
    v
生成 Scheme 表达式
    |
    v
再次调用 scheme_eval
    |
    v
返回最终结果
```

### 学习建议

不要把 Optional 1 和 Optional 2 当成两个孤立的编程题。

Optional 1 训练你理解 Scheme 表达式的结构；Optional 2
则要求你把这种结构理解运用到解释器的求值流程中。

建议重点掌握：

-   `Pair` 如何表示 Scheme 表达式。
-   `car`、`cdr` 如何拆解表达式。
-   `cons` 如何构造新的表达式。
-   `map` 如何递归处理表达式中的元素。
-   `scheme_eval` 如何区分普通函数和特殊形式。
-   普通函数与宏为什么采用不同的参数求值策略。

理解这些内容，才算真正掌握了这两个 Optional 背后的解释器设计思想。

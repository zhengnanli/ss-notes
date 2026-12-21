#import "lib.typ": *

= Linear Time-Invariant Systems
#show: lq.theme.schoolbook
#show: schoolbook-style

Linear Time-Invariant (LTI) systems constitute the cornerstone of signal processing and system analysis. Two fundamental properties, linearity and time invariance, render these systems both practically relevant and mathematically tractable. Many physical processes can be modeled as LTI systems, and they possess an important property: complete characterization through their response to a single elementary signal.

The key insight is that LTI systems satisfy the superposition property, enabling us to decompose complicated inputs into simpler components and analyze the system's response to each component separately. This topic develops the mathematical framework for analyzing LTI systems through convolution operations.

== Discrete-Time Signal Representation

In previous sections, we examined the special property of _sampling_ discrete-time signals using unit impulse functions:
$
  // x[n_0] delta[n-n_0] = cases(x[n_0] &\, quad n = n_0, 0 &\, quad n eq.not n_0)
  x[n] delta[n-n_0] = x[n_0] delta[n - n_0]
$
Therefore, we can express $x[n]$ as:
$
  x[n] = dots.c + x[-2] delta[n + 2] + x[-1] delta[n + 1] + x[0] delta[n] + x[1] delta[n - 1] + x[2] delta[n - 2] + dots.c
$
or compactly:
#eqalt(
  "x of n equals the sum over k from negative infinity to infinity of x of k times delta of n minus k.",
  $
    x[n] = sum_(k = -infinity)^(infinity) x[k] delta[n - k]
  $,
) <sifting>
This equation is called the _sifting property_ of the discrete-time unit impulse.

=== Convolution Sum

Using @sifting, we can express the input signal $x[n]$ as a linear combination of shifted unit impulses. Let $h_k [n]$ be the response of the linear system to the shifted impulse $delta[n-k]$. Then, from the superposition property for a linear system, the response $y[n]$ to the input $x[n]$ is a weighted linear combination of these basic responses:

$
  y[n] = sum_(k = -infinity)^(infinity) x[k] h_k [n]
$

If the system is further _time invariant_, then these responses to time-shifted unit impulses are all time-shifted versions of each other. Specifically, since $delta[n-k]$ is a time-shifted version of $delta[n]$, the response $h_k [n]$ is a time-shifted version of $h_0 [n]$:
$ h_k [n] = h_0[n-k] $
For notational convenience, we drop the subscript on $h_0 [n]$ and define the _unit impulse response_ as:
$ h[n] = h_0[n] $
That is, $h[n]$ is the output of the LTI system when $delta[n]$ is the input. Then for an LTI system, we define the output $y[n]$ using the _convolution sum_:

#note("Convolution Sum")[
  The output $y[n]$ of a discrete-time LTI system is given by:
  #eqalt(
    "y of n equals the sum over k from negative infinity to infinity of x of k times h of n minus k, which equals x of n convolved with h of n.",
    $ y[n] = sum_(k=-infinity)^(infinity) x[k] h[n-k] = x[n] star h[n] $,
  )
  This is the convolution sum, often denoted by the $star$ symbol.
]

*Physical interpretation*: The output at time $n$ represents the superposition of all "echoes" of the impulse response. Each echo $h[n-k]$ is a copy of $h[n]$ delayed by $k$ and scaled by the input value $x[k]$.

Another way of explaining the convolution sum is through the impulse response of LTI systems. The impulse response of an LTI system is defined as the output of the system when the input is an impulse, as in @fig-impulse-response.

#altfig(
  alt: "Block diagram of an LTI system. Input delta of n enters a block labeled T of dot, which outputs the impulse response h of n.",
  caption: [
    The impulse response is what the system $T{dot.c}$ returns when the input is
    the unit impulse. For an LTI system this single sequence determines the
    response to every other input.
  ],
  align(center)[
    #diagram(
      debug: false,
      node-stroke: 0.1em,
      mark-scale: 100%,
      edge(
        (-1, 0),
        "r",
        "-|>-",
        $delta[n]$,
        label-pos: -0.5,
        label-side: center,
      ),
      edge(
        (0, 0),
        "r",
        "-|>-",
        $h[n]$,
        label-pos: 1.6,
        label-side: center,
      ),
      node((0, 0), $T{dot.c}$, width: 4em),
    )],
) <fig-impulse-response>

We now would like to examine the system response to an arbitrary input $x[n]$. Per @sifting, the output of the system can be written as
$
  y[n] = T{ sum_(k=-infinity)^(infinity) x[k] delta [n-k]}
$

If the system is linear, we can change the order of operation (per the superposition property) as
$
  y[n] = T{ sum_(k=-infinity)^(infinity) x[k] delta [n-k]} = sum_(k = -infinity)^(infinity) x[k] T{ delta[n - k] }
$

Furthermore, if the system is also time-invariant, so that $delta[n] arrow.r h[n]$ implies $delta[n-k] arrow.r h[n-k]$, we have
$
  y[n] = sum_(k = -infinity)^(infinity) x[k] h[n - k]
$

Have you encountered the convolution sum before? Perhaps when multiplying two polynomials?

#example("Multiplying Two Polynomials")[
  Suppose we wish to multiply $a(x) = 3 x^2 + 2 x + 5$ by $b(x) = 2 x^2 + 8 x + 1$ using the convolution sum.

  We begin by collecting all coefficients into two vectors $bold("a") = mat(3, 2, 5, delim: "[")$ and $bold("b") = mat(2, 8, 1, delim: "[")$. Then, we reverse $bold("b")$ to obtain $accent(bold("b"), ~) = mat(1, 8, 2, delim: "[")$. We slide $accent(bold("b"), ~)$ to the left and multiply $3$ by $2$. The next step involves sliding $accent(bold("b"), ~)$ one position to the right, yielding $3 times 8 + 2 times 2 = 28$. The process continues until $accent(bold("b"), ~)$ slides out of the window. The resulting vector from convolving the two vectors is $mat(6, 28, 29, 42, 5, delim: "[")$, which corresponds to the polynomial $a(x) times b(x) = 6x^4+28x^3+29x^2+42x+5$.
]

=== Graphical Convolution Method

To compute $y[n]$ for a specific value of $n$, we employ the "flip, slide, and sum" approach:
1. Plot $x[k]$ as a function of $k$
2. Plot $h[n-k]$ as a function of $k$ (time-reverse $h[k]$ and shift by $n$)
3. Multiply the two sequences point-by-point: $x[k] h[n-k]$
4. Sum all products: $y[n] = sum_(k=-infinity)^(infinity) x[k] h[n-k]$

#example("Convolution Sum")[
  Suppose we would like to compute the convolution between $x[n] = {1, 4, 2, 5, 7}$ and $h[n] = {3, 2, 5}$. Note that the time indices are not specified as of now. To calculate the convolution, we do something very similar to multiplying two numbers, but we do not carry digits:

  #table(
    columns: (1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    inset: 3pt,
    align: center,
    stroke: none,
    "", "", "", "1", "4", "2", "5", "7",
    $times$, "", "", "", "", "3", "2", "5",
    table.hline(start: 0),
    "", "", "", "5", "20", "10", "25", "35",
    "", "", "2", "8", "4", "10", "14", "",
    "", "3", "12", "6", "15", "21", "", "",
    table.hline(start: 0),
    "=", "3", "14", "19", "39", "41", "39", "35",
  )
  The convolution sum is then $y[n] = {3, 14, 19, 39, 41, 39, 35}$. The only thing left is the time indices.
]


#attention("Convolution Sum")[
  #set math.equation(numbering: none)
  Consider an LTI system with impulse response $h[n]$ and input $x[n]$, as illustrated in @fig-conv-inputs. For this case, since only $x[0]$ and $x[1]$ are nonzero, the convolution sum simplifies to:
  $
    y[n] = x[0] h[n - 0] + x[1] h[n - 1] = 0.5 h[n] + 2 h [n - 1]
  $
  The two terms and their sum are shown in @fig-conv-sum.

  #let t = (-2, -1, 0, 1, 2, 3, 4)
  #let h = (0, 0, 1, 1, 1, 0, 0)
  #let h1 = (0, 0, 0, 1, 1, 1, 0)
  #let x = (0, 0, 0.5, 2, 0, 0, 0)
  #let y = (0, 0, 0.5, 2.5, 2.5, 2, 0)
  #altfig(
    alt: "Two stem plots side by side. Left: h of n equals one at n equal to zero, one, and two, and zero elsewhere. Right: x of n equals one half at n equal to zero, two at n equal to one, and zero elsewhere.",
    caption: [
      The impulse response $h[n]$ (left) and the input $x[n]$ (right) for the
      worked example. Only two samples of $x[n]$ are nonzero.
    ],
    align(center)[
      #grid(
        columns: (1fr, 1fr),
        column-gutter: 2em,
        [
          #lq.diagram(
            title: $h[n]$,
            xlabel: $n$,
            height: 2.5cm,
            width: 4cm,
            xlim: (-3, 6),
            ylim: (-0.2, 3),
            lq.stem(t, h),
          )],
        [
          #lq.diagram(
            title: $x[n]$,
            xlabel: $n$,
            height: 2.5cm,
            width: 4cm,
            xlim: (-3, 6),
            ylim: (-0.2, 3),
            lq.stem(t, x),
          )],
      )],
  ) <fig-conv-inputs>

  #altfig(
    alt: "Three stem plots showing the convolution components. Left: zero point five h of n with height one half at n equal to zero, one, and two. Middle: two h of n minus one with height two at n equal to one, two, and three. Right: the sum y of n showing values one half, two and a half, two and a half, and two at n equal zero through three.",
    caption: [
      The convolution as a superposition of shifted, scaled copies of $h[n]$:
      $0.5 h[n]$ (left) and $2 h[n-1]$ (middle) add to give $y[n]$ (right).
    ],
    align(center)[
      #grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 2em,
        [
          #lq.diagram(
            title: $0.5 h[n]$,
            xlabel: $n$,
            height: 2.5cm,
            width: 4cm,
            xlim: (-3, 6),
            ylim: (-0.2, 3),
            lq.stem(t, h.map(h => 0.5 * h)),
          )],
        [
          #lq.diagram(
            title: $2h[n-1]$,
            xlabel: $n$,
            height: 2.5cm,
            width: 4cm,
            xlim: (-3, 6),
            ylim: (-0.2, 3),
            lq.stem(t, h1.map(h1 => 2 * h1)),
          )],
        [
          #lq.diagram(
            title: $y[n]$,
            xlabel: $n$,
            height: 2.5cm,
            width: 4cm,
            xlim: (-3, 6),
            ylim: (-0.2, 3),
            lq.stem(t, y),
          )],
      )],
  ) <fig-conv-sum>
]


#example("Discrete-Time Convolution")[
  #set math.equation(numbering: none)
  Consider $x[n] = u[n] - u[n-5]$ and $h[n] = alpha^n (u[n] - u[n-7])$, where $alpha > 1$. Calculate the convolution of these two signals. Hint: $sum_(k=0)^n alpha^k = (1 - alpha^(n+1))/(1 - alpha)$ for all $n >= 0$. The two sequences are shown in @fig-dt-conv-inputs.

  #let n = range(-5, 16)
  #let xlims = (-5.3, 16.3)
  #let ylims = (-0.2, 10)
  #altfig(
    alt: "Two stem plots. Left: x of n is a rectangular pulse of height one for n from zero through four. Right: h of n is a growing geometric sequence alpha to the n with alpha greater than one, nonzero for n from zero through six.",
    caption: [
      The two sequences to be convolved: a rectangular pulse $x[n]$ of length
      five (left) and a growing geometric $h[n] = alpha^n$ of length seven
      (right), drawn here with $alpha = 1.35$.
    ],
    align(center)[
      #grid(
        columns: (1fr, 1fr),
        column-gutter: 2em,
        [
          #lq.diagram(
            title: $x[n]$,
            xlabel: $n$,
            xlim: xlims,
            ylim: ylims,
            height: 2cm,
            lq.stem(n, n.map(n => if n < 0 or n > 4 { 0 } else { 1 })),
          )],
        [
          #lq.diagram(
            title: $h[n]$,
            xlabel: $n$,
            xlim: xlims,
            ylim: ylims,
            height: 2cm,
            lq.stem(n, n.map(n => if n < 0 or n > 6 { 0 } else {
              calc.pow(1.35, n)
            })),
          )],
      )],
  ) <fig-dt-conv-inputs>

  - *Interval 1*: $n < 0$ or $n > 10$. There is no overlap between the nonzero portions of $x[k]$ and $h[n-k]$; therefore, $y[n] = 0$.

  - *Interval 2*: $0 <= n <= 4$:
    $
      y[n] = sum_(k=0)^n x[k] h[n-k] = sum_(k=0)^n alpha^(n-k) = alpha^n sum_(k=0)^n alpha^(-k) = alpha^n (1 - alpha^(-n-1)) / (1 - alpha^(-1)) = (1 - alpha^(n+1)) / (1 - alpha)
    $

  - *Interval 3*: $4 < n <= 6$. In this case, all of $x[k]$ overlaps with $h[n-k]$:
    $
      y[n] = sum_(k=0)^4 alpha^(n-k) = alpha^n sum_(k=0)^4 alpha^(-k) = alpha^n (1 - alpha^(-5)) / (1 - alpha^(-1)) = (alpha^(n-4) - alpha^(n+1)) / (1 - alpha)
    $

  - *Interval 4*: $6 < n <= 10$. Here the overlap starts at $k = n - 6$, and $n - 6 <= 4$:
    $
      y[n] = sum_(k = n-6)^4 alpha^(n - k) = alpha^n sum_(k = n-6)^4 alpha^(-k) = (alpha^(n-4) - alpha^7)/(1 - alpha)
    $

  Summarizing, we obtain:
  $
    y[n] = cases(
      0 & quad n < 0 "or" n > 10,
      display((1 - alpha^(n+1))/(1-alpha)) & quad 0 <= n <= 4,
      display((alpha^(n-4) - alpha^(n+1)) / (1 - alpha)) & quad 4 < n <= 6,
      display((alpha^(n-4)-alpha^7)/(1 - alpha)) & quad 6 < n <= 10
    )
  $
]

// Homework 4, problem 1 (question/bank.typ, conv_discrete_ramp_window_peak).
#example("Finding the peak of a convolution")[
  #set math.equation(numbering: none)
  Calculate the convolution between $x[n] = n{u[n+2]-u[n-5]}$ and $h[n] = u[n+1] - u[n-4]$. Plot your answer.

  - What is the peak value of $x[n] star h[n]$, and at what time instance $n$ does the peak occur? Try answering this question without doing an actual convolution.
  - Suppose the length of $x[n]$ is $M$, and the length of $h[n]$ is $N$. What is the length of the sequence $y[n] = x[n] star h[n]$?

  *Solution.* The input runs from $x[-2] = -2$ to $x[4] = 4$. The factor $h[n-k]$ equals one when $-1 <= n-k <= 3$ and zero elsewhere. Solving for $k$ gives a window of five consecutive samples.
  #eqalt(
    "The output at n sums x of k from k equals n minus three through n plus one.",
    $ y[n] = sum_(k=n-3)^(n+1) x[k]. $,
  )
  The four positive samples add to $1+2+3+4 = 10$, so no window can have a larger sum. Exactly two windows include all four and a zero. The window $0 <= k <= 4$ gives $y[3] = 10$. Sliding one place replaces $x[0]$ by $x[5]$, also zero, so $y[4] = 10$ as well.

  The first output index is the sum of the two starting indices. The last is $(M-1)+(N-1)$ samples later, giving a length of $M+N-1$. The indices in @fig-ramp-window run from $-2+(-1)=-3$ through $4+3=7$, a total of $7+5-1=11$ samples.

  To fill in the remaining values, start with $y[-3]=x[-2]=-2$. At each step add the sample entering the window and subtract the one leaving it. This gives $y[n] = y[n-1] + x[n+1] - x[n-4]$.

  #let ns = range(-3, 8)
  #let input(k) = if -2 <= k and k <= 4 { k } else { 0 }
  #let ys = ns.map(n => range(n - 3, n + 2).map(input).sum())
  #align(center, table(
    columns: (auto,) + (2.4em,) * ns.len(), align: center, stroke: none, inset: 3pt,
    table.header([$n$], ..ns.map(n => $#n$)),
    table.hline(stroke: 0.5pt),
    [$y[n]$], ..ys.map(y => $#y$),
  ))
  #cdiagram(
    alt: "From n equals minus three through seven, the output samples are minus two, minus three, minus three, minus two, zero, five, ten, ten, nine, seven, and four. The output is zero elsewhere.",
    caption: [The five-sample window sum. The two windows with the largest sum end at $k=4$ and $k=5$.],
    title: $y[n]$, xlabel: $n$, width: 11cm, height: 3.2cm,
    xlim: (-4, 8), ylim: (-4, 10.5),
    xaxis: (ticks: ns), yaxis: (ticks: ((5, $5$), (10, $10$))),
    lq.stem(ns, ys, stroke: 1.2pt, mark-size: 5pt),
    ..ns.filter(n => n != 0).map(n => lq.place(n, if n < 0 { 1.35 } else { -1.35 }, align: center, plabel[$#n$])),
    lq.place(-0.4, -3, align: center, plabel[$-3$]),
  ) <fig-ramp-window>
]

== Continuous-Time LTI Systems: The Convolution Integral

=== Signal Representation Using Impulses

#let x = lq.linspace(-2, 5, num: 100)
#let xd = lq.arange1(-2, 5, step: 0.3)
#let f(x) = 1.5 * calc.sin(x + 2) + 0.5 * calc.sin(3 * x)
#let make-staircase(x-vals, y-vals) = {
  let points = ()
  for i in range(x-vals.len() - 1) {
    let x1 = x-vals.at(i)
    let y1 = y-vals.at(i)
    let x2 = x-vals.at(i + 1)

    points.push((x1, y1))
    points.push((x2, y1))
  }
  points
}
#let yd = xd.map(x => f(x))
#let stair-coarse = make-staircase(xd, yd)

#cdiagram(
  alt: "Plot of a smooth continuous-time signal x of t overlaid with a staircase approximation drawn in blue. Two vertical dashed gray lines mark the width Delta between adjacent steps.",
  caption: [
    A continuous-time signal approximated by a staircase of pulses of width
    $Delta$. As $Delta arrow 0$ the sum of the pulses becomes the sifting
    integral $x(t) = integral x(tau) delta(t - tau) "d"tau$.
  ],
  title: $x(t)$,
  xlabel: $t$,
  ylim: (-2, 2),
  height: 5cm,
  width: 10cm,
  lq.plot(x, x.map(x => f(x)), mark: none),
  lq.plot(
    stair-coarse.map(p => p.at(0)),
    stair-coarse.map(p => p.at(1)),
    mark: none,
    stroke: (paint: c-blue, thickness: 0.4pt),
  ),
  lq.plot((xd.at(8), xd.at(8)), (0, yd.at(8)), mark: none, stroke: (
    dash: "dashed",
    paint: c-muted,
  )),
  lq.plot((xd.at(9), xd.at(9)), (0, yd.at(9)), mark: none, stroke: (
    dash: "dashed",
    paint: c-muted,
  )),
  lq.place(0.4, -0.2, align: left, plabel[$Delta$]),
) <fig-staircase>

As shown in @fig-staircase, we can approximate $x(t)$ as $x(t) approx sum_k x(k Delta) delta_Delta (t - k Delta) Delta$, which becomes exact in the limit:
$
  x(t) = lim_(Delta arrow 0) sum_(k = -infinity)^(infinity) x(k Delta) delta_Delta (t - k Delta) Delta
$
where $delta_Delta (t)$ is a pulse of width $Delta$ and height $1 \/ Delta$ starting at $t = 0$, so each term is a rectangle of width $Delta$ and height $x(k Delta)$. Through a limiting process from rectangular pulse approximations, any continuous-time signal can be expressed using the continuous-time sifting property, representing $x(t)$ as a weighted integral of shifted unit impulses:

#eqalt(
  "x of t equals the integral from negative infinity to infinity of x of tau times delta of t minus tau, d tau.",
  $ x(t) = integral_(-infinity)^(infinity) x(tau) delta(t - tau) "d"tau $,
)

=== Convolution Integral Derivation

Analogous to the discrete-time case, we apply the system to the sifting integral and use linearity and time invariance. For a continuous-time LTI system with impulse response $h(t)$, this gives:

#attention("Convolution Integral")[
  The output $y(t)$ of a continuous-time LTI system is given by:
  #eqalt(
    "y of t equals the integral from negative infinity to infinity of x of tau times h of t minus tau, d tau, which equals x of t convolved with h of t.",
    $
      y(t) = integral_(-infinity)^(infinity) x(tau) h(t - tau) "d"tau = x(t) star h(t)
    $,
  )

  This is the *convolution integral* or *superposition integral*.
]

*Key principle*: An LTI system is completely characterized by its impulse response $h(t)$ or $h[n]$. Knowledge of the impulse response enables computation of the system's response to any input.

#example("Continuous-Time Convolution")[
  #set math.equation(numbering: none)

  Consider $x(t) = e^(-a t) u(t)$ and $h(t) = u(t)$, where $a > 0$.

  For $t > 0$:
  $
    y(t) = integral_(-infinity)^infinity x(tau) h(t - tau) "d"tau = integral_0^t e^(-a tau) "d"tau = [-1/a e^(-a tau)]_0^t = (1-e^(-a t))/a
  $

  For $t < 0$: $y(t) = 0$. Therefore: $ y(t) = (1-e^(-a t))/a u(t) $
]

// Quiz 2, problem 6 and Exam 1, problem 7 (question/bank.typ, lti_continuous_integral).
#example("Impulse response and response to a pulse")[
  #set math.equation(numbering: none)
  Consider an LTI system described by the following relationship
  #eqalt(
    "The output is the integral from minus infinity to t of exp of minus three times the difference t minus tau, times x of tau, d tau.",
    $ y(t) = integral_(-infinity)^t e^(-3(t-tau)) x(tau) "d"tau. $,
  )
  - What is the impulse response, $h(tau)$, of this system?
  - Determine an expression for the output $y(t)$ when the input is $x(t) = u(t) - u(t-3)$.
  - Is an LTI system with impulse response $h(t) = e^(-3t) u(t+2)$ causal and stable? Justify your answer.

  *Solution.* The upper limit restricts the integral to $t-tau >= 0$. Writing that restriction as $u(t-tau)$ identifies $h(tau) = e^(-3 tau) u(tau)$.

  The pulse restricts the integration variable to the interval from $0$ to $3$. For $t < 0$ there is no overlap, so $y(t) = 0$. For $t >= 0$ the upper limit is $b = min(t, 3)$, so
  #eqalt(
    "Integrating from zero to b gives the difference of exp of minus three times t minus b and exp of minus three t, divided by three. The output rises until time three, then decays exponentially.",
    $
      y(t) = integral_0^b e^(-3(t-tau)) "d"tau = (e^(-3(t-b)) - e^(-3t))/3
      = cases((1-e^(-3t))\/3 & quad 0 <= t <= 3, (1-e^(-9)) e^(-3(t-3))\/3 & quad t > 3.)
    $,
  )
  The last question gives a different impulse response. It starts at $t=-2$, so the system is *noncausal*. It is *BIBO stable* because $integral_(-2)^infinity e^(-3t) "d"t = e^6\/3 < infinity$.
]

== Properties of Linear Time-Invariant Systems

=== Fundamental Properties of Convolution

1. Commutativity: Convolution is commutative:
  - Discrete-time: $x[n] star h[n] = h[n] star x[n]$
  - Continuous-time: $x(t) star h(t) = h(t) star x(t)$

2. Distributivity: Convolution distributes over addition:
  - Discrete-time: $x[n] star (h_1[n] + h_2[n]) = x[n] star h_1[n] + x[n] star h_2[n]$
  - Continuous-time: $x(t) star (h_1(t) + h_2(t)) = x(t) star h_1(t) + x(t) star h_2(t)$

  System interpretation: Parallel LTI systems can be combined into a single system with impulse response equal to the sum of individual impulse responses.

3. Associativity: Convolution is associative:
  - Discrete-time: $x[n] star (h_1[n] star h_2[n]) = (x[n] star h_1[n]) star h_2[n]$
  - Continuous-time: $x(t) star (h_1(t) star h_2(t)) = (x(t) star h_1(t)) star h_2(t)$

  System interpretation: A cascade of LTI systems is equivalent to a single system with impulse response $h_1 star h_2$; with commutativity, the order of the cascade does not matter.

=== System Characteristics

1. Memory:
  - Memoryless: $h[n] = K delta[n]$ (discrete) or $h(t) = K delta(t)$ (continuous)
  - With memory: $h[n] != 0$ for some $n != 0$, or $h(t) != 0$ for some $t != 0$

2. Invertibility: An LTI system is invertible if there exists an inverse LTI system with impulse response $h_i$ such that:
  - Discrete-time: $h[n] star h_i [n] = delta[n]$
  - Continuous-time: $h(t) star h_i (t) = delta(t)$

3. Causality: An LTI system is causal if and only if:
  - Discrete-time: $h[n] = 0$ for $n < 0$
  - Continuous-time: $h(t) = 0$ for $t < 0$

  Physical meaning: The impulse response is zero before the impulse occurs.

4. Stability: An LTI system is stable if and only if its impulse response is absolutely summable, in discrete time, or absolutely integrable, in continuous time:
  - Discrete-time: $sum_(k=-infinity)^(infinity) |h[k]| < infinity$
  - Continuous-time: $integral_(-infinity)^(infinity) |h(tau)| "d"tau < infinity$

  This is both necessary and sufficient for bounded-input-bounded-output (BIBO) stability.

=== Unit Step Response

The unit step response $s[n]$ or $s(t)$ is related to the impulse response by:
- *Discrete-time*: $s[n] = sum_(k=-infinity)^n h[k]$ and $h[n] = s[n] - s[n-1]$
- *Continuous-time*: $s(t) = integral_(-infinity)^t h(tau) "d"tau$ and $h(t) = ("d"s(t))/("d"t)$

#example("Stability of Infinite Impulse Response (IIR) Systems")[
  #set math.equation(numbering: none)
  We are interested in the linearity, causality, and stability of the following system:
  $
    y[n] = x[n] - x[n-1] - y[n-1]
  $

  This system is generally referred to as an infinite impulse response (IIR) system. It is a type of digital filter that is widely used in signal processing. The general form of an IIR filter is @lccdedt with $a_0 = 1$, solved for $y[n]$:
  $
    y[n] = sum_(k = 0)^M b_k x[n - k] - sum_(k = 1)^N a_k y[n - k]
  $

  - It is causal.
  - Regarding BIBO stability,
  $
    |y[n]| = abs(sum_k x[k] h[n-k]) <= sum_k |x[k]| |h[n-k]| <= ||x||_infinity sum_k |h[n-k]| = ||x||_infinity sum_k |h[k]| = B_x sum_k |h[k]|
  $
  where $B_x = ||x||_infinity = sup_n |x[n]|$ bounds the input, so the question is whether $sum_k |h[k]|$ is finite. To find out, we assume initial rest and give the system an impulse, i.e., $x[n] = [1, 0, 0, dots.c]$. We then have
  $
    y[0] & = x[0] - 0 - 0 = 1 \
    y[1] & = x[1] - x[0] - y[0] = 0 - 1 - 1 = -2 \
    y[2] & = x[2] - x[1] - y[1] = 0 - 0 + 2 = 2 \
    y[3] & = x[3] - x[2] - y[2] = 0 - 0 - 2 = -2 \
    y[4] & = dots.c
  $
  The impulse response is $h[n] = delta[n] + 2 (-1)^n u[n-1]$. The sum $sum_k |h[k]| = 1 + sum_(n = 1)^infinity |2 (-1)^n| = 1 + sum_(n=1)^infinity 2$ diverges, so the system is *not* BIBO stable. Its z-transform, $H(z) = (1 - z^(-1)) \/ (1 + z^(-1))$, has a pole at $z = -1$, on the unit circle. In the topic on the z-transform (@sec-z-lti), we will see that this alone rules out stability: _a causal system is stable if and only if all poles of its system function lie strictly inside the unit circle._
  - To examine the linearity and time-invariance, we can use mathematical induction. For a signal $x[n]$ that starts at time zero,
  $
    y[0] & = x[0] \
    y[1] & = x[1] - x[0] - y[0] = x[1] - x[0] - x[0] = x[1] - 2 x[0] \
    y[2] & = x[2] - x[1] - y[1] = x[2] - 2x[1] + 2x[0] \
    y[3] & = x[3] - x[2] - y[2] = x[3] - 2x[2] + 2x[1] - 2x[0] \
    y[4] & = dots.c
  $
  If the input is now replaced by $x_1[n] eq.delta x[n - m]$, which is $x[n]$ delayed by $m$ samples, then the output $y_1[n] = 0$, for all $n < m$, followed by
  $
        y_1[m] & = x[0] \
    y_1[m + 1] & = x[1] - x[0] - y_1[m] = x[1] - 2x[0] \
    y_1[m + 2] & = x[2] - x[1] - y_1[m+1] = x[2] - 2x[1] + 2x[0] \
    y_1[m + 3] & = dots.c
  $
  or in other words, $y_1[n] = y[n - m], forall n >= m >= 0$. Under initial rest, each output sample is a fixed linear combination of present and past inputs, and delaying the input delays the output; the system is therefore LTI.
]

=== (optional) Correlation

Convolution asks how a system responds to a signal. A closely related operation, _correlation_, asks how much two signals resemble each other when one is slid past the other. Radar, sonar, and GPS receivers all use it to measure delay, and it is the starting point of the matched filter in the random-processes topic.

#definition("Cross-Correlation and Autocorrelation")[
  For two finite-energy signals, the _cross-correlation_ at lag $ell$ (or $tau$) is
  $
    r_(x y)[ell] = sum_(n = -infinity)^infinity x[n] y^*[n - ell], quad quad r_(x y)(tau) = integral_RR x(t) y^*(t - tau) "d"t
  $
  The _autocorrelation_ is the cross-correlation of a signal with itself, $r_x [ell] = r_(x x)[ell]$ and $r_x (tau) = r_(x x)(tau)$. For real signals the conjugates have no effect.
]

Correlation is a convolution in disguise. Writing out the convolution of $x[n]$ with $y^*[-n]$ gives
$
  x[ell] star y^*[-ell] = sum_(k = -infinity)^infinity x[k] y^*[-(ell - k)] = sum_(k = -infinity)^infinity x[k] y^*[k - ell] = r_(x y)[ell]
$
and likewise $r_(x y)(tau) = x(tau) star y^*(-tau)$. Correlating with $y$ is therefore the same as passing $x$ through an LTI system whose impulse response is $y$ reversed in time (and conjugated). In terms of the graphical convolution method, correlation slides $y$ past $x$ without first reversing it.

The autocorrelation has three properties that follow directly from the definition. We state them in discrete time; the continuous-time versions are identical with sums replaced by integrals.
1. At zero lag it is the energy: $r_x [0] = sum_n |x[n]|^2 = E_x$.
2. It is conjugate symmetric: $r_x [-ell] = r_x^* [ell]$. For a real signal it is even.
3. It is largest at zero lag: $|r_x [ell]| <= r_x [0]$ for every $ell$. This is the Cauchy--Schwarz inequality, $|sum_n x[n] x^*[n - ell]|^2 <= sum_n |x[n]|^2 sum_n |x[n - ell]|^2 = E_x^2$.

The third property is what makes correlation useful for measuring delay: a signal resembles itself best when it is lined up with itself.

#example("Autocorrelation and Delay Estimation")[
  Let $x[n] = delta[n] + 2 delta[n - 1] + 3 delta[n - 2]$. Sliding $x$ past itself and summing the overlapping products,
  $
    r_x [0] = 1^2 + 2^2 + 3^2 = 14, quad r_x [plus.minus 1] = 1 dot 2 + 2 dot 3 = 8, quad r_x [plus.minus 2] = 1 dot 3 = 3
  $
  and $r_x [ell] = 0$ for $|ell| > 2$. As expected, $r_x$ is even with its peak $r_x [0] = E_x = 14$.

  Now suppose a receiver observes an echo $y[n] = x[n - 2]$ and does not know the delay. The cross-correlation of the echo with the transmitted signal is
  $
    r_(y x)[ell] = sum_n x[n - 2] x[n - ell] = r_x [ell - 2]
  $
  which is $r_x$ shifted to the right by two. Its peak sits at $ell = 2$, the unknown delay (@fig-xcorr).

  #let lags = range(-3, 6)
  #let rx(l) = if l == 0 { 14 } else if calc.abs(l) == 1 { 8 } else if calc.abs(l) == 2 { 3 } else { 0 }
  #altfig(
    alt: "Two stem plots against the lag ell from minus three to five. Left: the autocorrelation r sub x of ell, with values 3, 8, 14, 8, 3 at lags minus two through two and a peak of 14 at lag zero. Right: the cross-correlation r sub y x of ell, the same shape shifted right by two, with its peak of 14 at lag two.",
    caption: [
      The autocorrelation $r_x [ell]$ peaks at zero lag (left). The
      cross-correlation of the echo $y[n] = x[n - 2]$ with $x[n]$ is the same
      shape shifted to $ell = 2$, so the location of its peak reveals the delay (right).
    ],
    align(center)[
      #grid(
        columns: 2,
        column-gutter: 2em,
        lq.diagram(
          title: $r_x [ell]$,
          xlabel: $ell$,
          width: 5cm,
          height: 3cm,
          ylim: (0, 16),
          lq.stem(lags, lags.map(rx)),
        ),
        lq.diagram(
          title: $r_(y x)[ell]$,
          xlabel: $ell$,
          width: 5cm,
          height: 3cm,
          ylim: (0, 16),
          lq.stem(lags, lags.map(l => rx(l - 2)), color: c-blue),
        ),
      )
    ],
  ) <fig-xcorr>
]

For a periodic signal the sum or integral over all time does not converge, so we correlate over one period instead. For a real signal $f(t)$ with period $1$,
$
  R(tau) = integral_0^1 f(t) f(t + tau) "d"t
$
This $R(tau)$ is itself periodic, and it is again largest at $tau = 0$, where it equals the average power of $f(t)$. In the Fourier-series topic, a homework problem asks you to show that the Fourier series coefficients of $R(tau)$ are the squared magnitudes $|hat(f)(n)|^2$ of those of $f(t)$, so the autocorrelation keeps the magnitude of every harmonic and discards its phase.



== Causal LTI Systems with Differential and Difference Equations

An important class of continuous-time systems comprises those for which the input and output are related through a _linear constant-coefficient differential equation_. Its discrete-time counterpart is termed a _linear constant-coefficient difference equation_.

=== Linear Constant-Coefficient Differential Equations

Linear constant-coefficient differential equations (LCCDE) of finite order always take the following form:
$
  a_N y^((N)) (t) + a_(N-1) y^((N-1)) (t) + dots.c + a_1 y^prime (t) + a_0 y(t) = b_0 x(t) + b_1 x^prime (t) + dots.c + b_M x^((M)) (t)
$

#note("General Form - CT")[
  The general form of an LCCDE is:
  #eqalt(
    "Sum from i equals zero to N of a sub i times the i-th derivative of y of t equals sum from j equals zero to M of b sub j times the j-th derivative of x of t, with all coefficients real.",
    $
      sum_(i=0)^N a_i ("d"^i y(t))/("d"t^i) = sum_(j=0)^M b_j ("d"^j x(t))/("d"t^j), quad a_i, b_j in RR
    $,
  )
  or equivalently:
  #eqalt(
    "Sum from k equals zero to N of a sub k times the k-th derivative of y of t equals sum from k equals zero to M of b sub k times the k-th derivative of x of t.",
    $
      sum_(k = 0)^N a_k y^((k)) (t) = sum_(k = 0)^M b_k x^((k)) (t), quad a_k, b_k in RR
    $,
  )
  The order $N$ refers to the highest derivative of the output $y(t)$. For the LCCDE to describe a causal LTI system, we impose the *initial rest condition*: if $x(t) = 0$ for $t <= t_0$, then $y(t) = 0$ for $t <= t_0$.
  // This condition ensures the system is both LTI and causal.

  The complete solution is $y(t) = y_p (t) + y_h (t)$, where
  - $y_p (t)$ is the particular solution (forced response), and
  - $y_h (t)$ is the homogeneous solution (natural response).
]

#example("First-Order Differential Equation - Continuous Time")[
  #set math.equation(numbering: none)
  Now, let us find the solution of:
  $
    ("d"y(t))/("d"t) + 2 y(t) = x(t)
  $
  when the input signal is:
  $
    x(t) = K e^(3t) u(t)
  $
  where $K in RR$. The complete solution consists of the sum of a _particular solution_, $y_p (t)$, and a _homogeneous solution_, $y_h (t)$:
  $
    y(t) = y_p (t) + y_h (t)
  $
  where $y_p (t)$ satisfies the differential equation for the given $x(t)$, and $y_h (t)$ is a solution of the homogeneous differential equation:
  $
    ("d"y(t)) / ("d"t) + 2 y(t) = 0
  $

  *Particular solution*

  To find a particular solution, we assume the output has the same form as the input:
  $
    y_p (t) = Y e^(3t), quad t > 0
  $
  where $Y$ is a constant we must determine. Substituting:
  $
    3 Y e^(3t) + 2 Y e^(3t) = K e^(3t)
  $
  Then we have $Y = K / 5$; therefore:
  $
    y_p (t) = K / 5 e^(3 t), quad t > 0
  $

  *Homogeneous solution*

  To determine $y_h (t)$, we hypothesize a solution of the form:
  $
    y_h (t) = A e^(s t)
  $ <yht>

  Substituting:
  $
    A s e^(s t) + 2 A e^(s t) = A e^(s t) (s + 2) = 0
  $
  We obtain $s = -2$. Therefore, the solution for the differential equation is:
  $
    y(t) = A e^(-2 t) + K / 5 e^(3 t), quad t > 0
  $
  To determine $A$, we enforce the rest condition by evaluating $y(t)$ at $t = 0$ and setting $y(0) = 0$. We obtain $A = - K / 5$. Therefore:
  $
    y(t) = K / 5 [e^(3 t) - e^(-2 t)] u(t)
  $
]

=== Linear Constant-Coefficient Difference Equations

Similar to the continuous-time counterpart, discrete-time linear constant-coefficient difference equations are defined as:

#note("General Form - DT")[
  The general form for discrete-time LCCDE is:
  #eqalt(
    "Sum from k equals zero to N of a sub k times y of n minus k equals sum from k equals zero to M of b sub k times x of n minus k.",
    $
      sum_(k=0)^N a_k y[n-k] = sum_(k=0)^M b_k x[n-k], quad a_k, b_k in RR
    $,
  ) <lccdedt>

  This can be rearranged into recursive form:
  $
    y[n] = 1/a_0 (sum_(k=0)^M b_k x[n-k] - sum_(k=1)^N a_k y[n-k])
  $
]

An equation of this type can be solved analogously to differential equations. Specifically, the solution $y[n]$ can be written as the sum of a particular solution to @lccdedt and a solution to the homogeneous equation:
$
  sum_(k = 0)^N a_k y[n-k] = 0
$

One key difference between the discrete-time and continuous-time versions of the LCCDE is that the discrete-time version can be solved iteratively.

#example("First-Order Difference Equation - Discrete Time", breakable: false)[
  #set math.equation(numbering: none)

  Consider the difference equation:
  $
    y[n] - 1/2 y[n-1] = x[n]
  $
  which can be expressed as:
  $
    y[n] = x[n] + 1/2 y[n-1]
  $

  Suppose we impose the condition of initial rest and consider the input $x[n] = K delta[n]$. In this case, $x[n] = 0$ for $n < 0$. The condition of initial rest implies $y[n] = 0$ for $n <= -1$, giving us the initial condition $y[-1] = 0$. Starting from the initial condition, we can solve for successive values of $y[n]$ for $n >= 0$:
  $
    y[0] & = x[0] + 1/2 y[-1] = K \
    y[1] & = x[1] + 1/2 y[0] = 1/2 K \
    y[2] & = x[2] + 1/2 y[1] = 1/4 K \
         & dots.v \
    y[n] & = (1/2)^n K quad n >= 0
  $
  Setting $K = 1$ gives the impulse response:
  $
    h[n] = (1/2)^n u[n]
  $
]

*System classification*:
- *FIR (Finite Impulse Response)*: $N = 0$, finite duration $h[n]$
- *IIR (Infinite Impulse Response)*: $N >= 1$ (recursive); $h[n]$ is in general of infinite duration

// Final exam, version 045, question 10 (bubblesheets/exams/fnl.toml, fir_truncation_estimate).
#example("Truncating the impulse response of an echo", breakable: false)[
  #set math.equation(numbering: none)
  An echo effect is the causal LTI system $y[n] = 1/4 y[n - 1] + x[n]$, with impulse response #box[$h[n] = (1/4)^n u[n]$]. To save computation, it is approximated by the FIR filter that keeps only the first $N$ samples of the impulse response. We have $h_N [n] = h[n]$ for $0 <= n <= N - 1$, and $h_N [n] = 0$ otherwise. For a constant input, the FIR filter's output falls short of the true output. What is the smallest $N$ for which it falls short by at most $1 \/ 500$ of the true output, and what does the approximation still get wrong?

  *Solution.* For a constant input $x[n] = c > 0$, convolution multiplies $c$ by the sum of the filter coefficients. The full output is $y = c\/(1-1\/4) = 4c\/3$. The first omitted sample has index $N$. Summing the missing tail gives
  #eqalt(
    "The omitted output equals c times the sum of one quarter to the k from k equals N to infinity. Dividing by the full output of four c over three leaves the relative error four to the minus N.",
    $ y - y_N = c sum_(k=N)^infinity (1/4)^k = (4c)/3 (1/4)^N, quad (y-y_N)/y = 4^(-N). $,
  )
  We need $4^N >= 500$. Since $4^4 = 256 < 500$ and $4^5 = 1024 >= 500$, the minimum is *five samples*, with indices $0$ through $4$. The FIR response is zero from $n=5$ onward. The true echo keeps decaying, so every finite truncation loses part of it.
]

=== Block Diagram Representations

*Basic elements*:
- *Discrete-time*: Adder, coefficient multiplier, unit delay ($D$)
- *Continuous-time*: Adder, coefficient multiplier, differentiator, integrator

@fig-adder shows two ways of drawing addition:
#altfig(
  alt: "Two equivalent adder block diagrams. Left: x sub one of n enters a plus node from the left and x sub two of n enters from the bottom; the output x sub one of n plus x sub two of n exits to the right. Right: the same summation drawn as a junction node with the two inputs and one output.",
  caption: [
    Two equivalent ways of drawing an adder: an explicit summing node (left) and
    a bare junction (right).
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      [
        #diagram(
          debug: false,
          node-stroke: 0.1em,
          mark-scale: 100%,
          edge(
            (-1, 0),
            "r",
            "-|>-",
            $x_1[n]$,
            label-pos: -0.5,
            label-side: center,
          ),
          edge(
            (0, 0.9),
            "t",
            "-|>-",
            $x_2[n]$,
            label-pos: 0,
            label-side: center,
          ),
          edge(
            (0, 0),
            "r",
            "-|>-",
            $x_1[n] + x_2[n]$,
            label-pos: 2,
            label-side: center,
          ),
          node((0, 0), $+$, radius: 1em),
        )],
      [#diagram(
        debug: false,
        node-stroke: 0.1em,
        spacing: (15mm, 10mm),
        mark-scale: 100%,
        edge(
          (-1, 0),
          "r",
          "-|>-",
          $x_1[n]$,
          label-pos: -0.3,
          label-side: center,
        ),
        edge(
          (0, -1),
          "b",
          "-|>-",
          $x_2[n]$,
          label-pos: -0.3,
          label-side: center,
        ),
        edge(
          (0, 0),
          "r",
          "-|>-",
          $x_1[n] + x_2[n]$,
          label-pos: 1.8,
          label-side: center,
        ),
        node((0, 0)),
      )],
    )],
) <fig-adder>

@fig-mult-delay shows multiplication by a coefficient and a unit delay:
#altfig(
  alt: "Two block diagrams. Left: a coefficient multiplier where input x of n is scaled by a, producing output a times x of n. Right: a unit delay block labeled D that maps x of n to x of n minus one.",
  caption: [
    The remaining two elements: a coefficient multiplier (left) and a unit delay
    $D$ (right).
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      [#diagram(
        debug: false,
        node-stroke: 0.1em,
        spacing: (15mm, 10mm),
        mark-scale: 100%,
        edge(
          (-1, 0),
          "r",
          "-",
          $x[n]$,
          label-pos: -0.3,
          label-side: center,
        ),
        edge((-0.5, 0), "r", "-|>-", $a$),
        edge(
          (0, 0),
          "r",
          "-|>-",
          $a x[n]$,
          label-pos: 1.3,
          label-side: center,
        ),
        node((0, 0)),
      )],
      [
        #diagram(
          debug: false,
          node-stroke: 0.1em,
          mark-scale: 100%,
          edge(
            (-1, 0),
            "r",
            "-|>-",
            $x[n]$,
            label-pos: -0.5,
            label-side: center,
          ),
          edge(
            (0, 0),
            "r",
            "-|>-",
            $x[n-1]$,
            label-pos: 1.6,
            label-side: center,
          ),
          node((0, 0), $D$, width: 2em),
        )],
    )],
) <fig-mult-delay>

// Keep the lead-in on the same page as its diagram.
#block(breakable: false)[
  Finally, the causal system described by the first-order difference equation:
  #eqalt(
    "y of n plus a times y of n minus one equals b times x of n.",
    $ y[n] + a y[n-1] = b x[n] $,
  )
  has the following block diagram:
  #altfig(
    alt: "Block diagram of the first-order discrete-time system. Input x of n is multiplied by b and feeds into a summing junction; the junction output goes to y of n and also through a unit delay D, whose output is scaled by minus a and fed back to the summer.",
    caption: [
      The first-order difference equation $y[n] + a y[n-1] = b x[n]$ drawn with an
      adder, two multipliers, and one unit delay. The delay in the feedback path
      is what makes the response infinite in length.
    ],
    align(center)[
    #diagram(
      debug: false,
      node-stroke: 0.1em,
      mark-scale: 100%,
      edge(
        (-1, 0),
        "r",
        "-|>-",
        $x[n]$,
        label-pos: -0.5,
        label-side: center,
      ),
      edge(
        (1, 0),
        "r",
        "-|>-",
        $y[n]$,
        label-pos: 1.6,
        label-side: center,
      ),
      edge((0, 0), "r", "-|>-"),
      edge((-1, 0), "r", "-|>-", $b$),
      edge((1, 0), "d", "-|>-"),
      edge((1, 1), (1, 2), (0, 2), (0, 0), "-|>-", $-a$),
      node((0, 0), $+$),
      node((1, 1), $D$, width: 2em),
    )
  ],
  )
]

// Keep the lead-in on the same page as its diagram.
#block(breakable: false)[
  Similarly, the continuous-time counterpart defined as:
  #eqalt(
    "y of t equals negative one over a times the derivative of y of t with respect to t plus b over a times x of t.",
    $ y(t) = -1/a ("d"y(t)) / ("d"t) + b/a x(t) $,
  )
  can be represented by the following block diagram:
  #altfig(
    alt: "Block diagram of the first-order continuous-time system. Input x of t is scaled by b over a into a summer; the summer output is y of t and is also fed through a differentiator block labeled d by d t, whose output is scaled by negative one over a and returned to the summer.",
    caption: [
      The continuous-time counterpart, with the unit delay replaced by a
      differentiator.
    ],
    align(center)[
    #diagram(
      debug: false,
      node-stroke: 0.1em,
      mark-scale: 100%,
      edge(
        (-1, 0),
        "r",
        "-|>-",
        $x(t)$,
        label-pos: -0.5,
        label-side: center,
      ),
      edge(
        (1, 0),
        "r",
        "-|>-",
        $y(t)$,
        label-pos: 1.6,
        label-side: center,
      ),
      edge((0, 0), "r", "-|>-"),
      edge((-1, 0), "r", "-|>-", $b/a$),
      edge((1, 0), "d", "-|>-"),
      edge((1, 1), (1, 2), (0, 2), (0, 0), "-|>-", $-1/a$),
      node((0, 0), $+$),
      // Not `D`: that letter is the unit delay in the discrete-time diagram
      // above, and this block is a differentiator.
      node((1, 1), $"d"/("d"t)$, width: 3em),
    )
  ],
  )
]

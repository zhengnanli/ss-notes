#import "lib.typ": *

= Introduction

Signals describe a wide variety of physical phenomena. In this course, we intend to develop and analyze signals within an analytical framework using mathematical descriptions and representations. Signals are represented mathematically as functions of one or more _independent_ variables. For example, a speech signal is represented mathematically by acoustic pressure as a function of time. In civil engineering, for example, the annual average vertical wind profile gives wind speed as a function of height. @fig-o2-spectrum shows results from spectroscopy, measuring relative intensity as a function of wavelength.

#let (λ, intensity) = lq.load-txt(
  read("spectrum_o2.txt"),
  skip-rows: 2,
  delimiter: " ",
)
// Named in full: a bare `h`, `c`, or `e` at file scope shadows Typst's `h()`
// spacing function and reads as the mathematical constants everywhere below.
#let planck = 6.62607015e-34
#let light-speed = 299792458
#let elem-charge = 1.602176634e-19
// Photon energy in eV from wavelength in nm: E = h c / (lambda e), with the
// 1e9 carrying nm to m.
#let nm-to-ev = 1e9 * planck * light-speed / elem-charge

#cdiagram(
  alt: "Spectroscopy plot showing relative intensity versus wavelength in nm for the oxygen molecule, with a secondary top axis showing photon energy in eV.",
  caption: [
    An emission spectrum of molecular oxygen: relative intensity against
    wavelength, with photon energy on the upper axis. The independent variable
    here is wavelength rather than time.
  ],
  width: 10cm,
  margin: 3%,

  xaxis: (offset: 0, mirror: false),
  xlabel: [Wavelength (nm)],
  ylabel: [Relative intensity],

  lq.plot(λ, intensity, mark: none),

  lq.xaxis(
    position: top,
    label: [Energy (eV)],
    offset: 0,
    exponent: 0,
    tick-distance: 5e-5,
    functions: (λ => nm-to-ev / λ, E => nm-to-ev / E),
  ),
) <fig-o2-spectrum>

In this course, most of our signals are functions of time, or in other words, time series. We will consider two types of signals: *continuous-time* (CT) signals and *discrete-time* (DT) signals. In general, we use $t$ to represent continuous time and $n$ for discrete time. In addition, we denote continuous-time signals as $x(t)$ and discrete-time signals as $x[n]$. We will start by discussing a few typical signals.

We begin by defining signal energy and power. The signal energy is defined as

#eqalt(
  "Signal energy E_infinity is defined as the integral over all real t of the squared magnitude of x(t).",
  $ E_infinity eq.delta integral_RR |x (t)|^2 "d"t $,
)

and the signal power is defined as
#eqalt(
  "Signal power P_infinity is defined as the limit as T goes to infinity of one over 2T times the integral from -T to T of the squared magnitude of x(t).",
  $ P_infinity eq.delta lim_(T arrow infinity) 1/(2T) integral_(-T)^(T) |x(t)|^2 "d"t $,
)
that is, the energy in a window of length $2T$, averaged over that window, as
the window grows without bound.

== Typical Signals
#show: lq.theme.schoolbook
#show: schoolbook-style

// === Basic Types of Signals

=== Continuous versus Discrete Signals

Continuous-Time Signal: the independent variable is continuous, and the signal is defined for every value it takes. For example, position of a vehicle as a function of time; sun intensity as a function of time in a day.

Discrete-Time Signal: the independent variable takes only certain values, so the signal is defined only at those values. For example, luggage lost each day at an airport, pixels in an image.

=== Analog versus Digital Signals

Analog Signal: over a finite interval, the signal can take an infinite number of values.

Digital Signal: over a finite interval, the signal can take only a finite number of values.

A discrete-time signal can be _sampled_ from a continuous-time signal. We will discuss the process of sampling in great detail later in this class.

=== Deterministic versus Random Signals

Deterministic Signal: can be defined via a specific mathematical function. For example, the output voltage of a circuit.

Random Signal: can only be described using probabilistic models. For example, the noise in a sensor's readings.

=== Periodic and Aperiodic Signals

Periodic signals are those which repeat after a finite fixed time interval has elapsed. The smallest positive $T$ for which $x(t) = x(t + T)$ for all $t$ is defined as the (fundamental) period.

#example("Periodic and Aperiodic Signals")[
  - $x(t) = cos(2 pi t) + sin (2 t)$ is not periodic. The component periods $1$ and $pi$ have an irrational ratio, so no common period exists.
  - $x[n] = cos (2 n)$ is also aperiodic. Periodicity requires $2 N = 2 pi k$ for integers $N > 0$ and $k$, i.e., $N = pi k$, and no integer $N$ satisfies this.
  - $x[n] = cos( pi n^2 )$, however, is periodic. The sequence evaluates to $1, -1, 1, -1, dots$, so it has a period of $2$.
]

=== Finite and Infinite Signals

Finite signals are defined over a fixed time interval. Infinite signals are defined over all time, i.e., $t in (-infinity, infinity)$, or $t in RR$. In the discrete-time case, $n in ZZ$.

=== Even versus Odd Signals

A signal is even if when time is reversed, you obtain the same signal, i.e., $x(-t) = x(t)$, or $x[-n] = x[n]$. A signal is odd if when time is reversed, you obtain the negative of the signal, i.e., $x(-t) = -x(t)$, or $x[-n] = -x[n]$.

Given a signal $x(t)$, we can obtain the even and odd components $x_e (t)$ and $x_o (t)$ as follows
$
  x_e (t) = 1/2 [ x(t) + x(-t) ]
$
and
$
  x_o (t) = 1/2 [ x(t) - x(-t) ]
$

// Homework 2, problem 4 (question/bank.typ, basic_even_odd).
#example("Splitting a ramp and a plateau into even and odd parts")[
  #set math.equation(numbering: none)
  Decompose the signal $x(t)$ below into its even and odd components. Sketch and label carefully the even and odd components.

  *Solution.* Read the left panel of @fig-ramp-parts. For $0 <= t <= 2$, the two values to average are $x(t) = 1$ and $x(-t) = 1 - t$. Their average is $1 - t\/2$ and half their difference is $t\/2$. Reflect the average across the vertical axis. For the odd part, reflect and change the sign. This gives
  #eqalt(
    "For absolute t at most two, the even part is one minus absolute t over two, and the odd part is t over two.",
    $ x_e (t) = 1 - abs(t)/2, quad x_o (t) = t/2, quad |t| <= 2. $,
  )
  Both parts vanish outside this interval. Adding them recovers the plateau on the right and the ramp $1+t$ on the left.

  // The three knots specify the signal on [-2, 2]. Extend it by zero on both sides.
  #let ramp(t) = calc.min(1 + t, 1)
  #let knots = (-2, 0, 2)
  #let panel(title, signal) = cdiagram(
    title: title, xlabel: $t$, width: 5cm, height: 2.5cm,
    xlim: (-3, 3), ylim: (-1.4, 1.4),
    xaxis: (ticks: (-2, 2)), yaxis: (ticks: (-1, 1)),
    lq.plot((-3, -2, ..knots, 2, 3), (0, 0, ..knots.map(signal), 0, 0), mark: none, stroke: series-stroke(0)),
    lq.place(-2.4, -0.36, align: center, plabel[$-2$]),
    lq.place(2.3, -0.36, align: center, plabel[$2$]),
    lq.place(-0.26, 1.22, align: center, plabel[$1$]),
    lq.place(-0.37, -1, align: center, plabel[$-1$]),
  )
  #altfig(
    alt: "The input rises from minus one at t equals minus two to one at zero, then stays at one through t equals two. Its even part is a triangle of height one. Its odd part is a ramp from minus one to one.",
    caption: [The signal $x(t)$, its even part $x_e (t)$, and its odd part $x_o (t)$.],
    grid(
      columns: 3, column-gutter: 1em,
      panel($x(t)$, ramp),
      panel($x_e (t)$, t => (ramp(t) + ramp(-t)) / 2),
      panel($x_o (t)$, t => (ramp(t) - ramp(-t)) / 2),
    ),
  ) <fig-ramp-parts>
]

=== Complex Exponential and Sinusoidal Signals

The continuous-time _complex exponential signal_ is of the form
#eqalt(
  "Continuous-time complex exponential signal: x(t) equals C times e to the (a t), where C and a are in general complex.",
  $ x(t) = C e^(a t) $,
)
where $C$ and $a$ are, in general, complex numbers. This signal form serves as a building block for analyzing more complicated signals and systems.

We start by examining the simplest case: _real exponential signals_, where both $C$ and $a$ are real numbers. The behavior of these signals is determined by the sign of the parameter $a$, as illustrated in @fig-real-exp: when $a$ is positive, the signal exhibits exponential growth as time increases, while when $a$ is negative, the signal decays exponentially toward zero. These exponential behaviors model physical phenomena such as population growth, radioactive decay, and the charging and discharging of capacitors in electrical circuits.

#let x = lq.linspace(-2.3, 2.3)
#altfig(
  alt: "Two plots of the real exponential x(t) = C e^(a t). Left, for a > 0: exponential growth from near zero up to about t = 2.3. Right, for a < 0: exponential decay from a peak near t = -2.3 toward zero as t increases.",
  caption: [
    The real exponential $x(t) = C e^(a t)$ with $a$ and $C$ real, growing for
    $a > 0$ (left) and decaying for $a < 0$ (right).
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      cdiagram(
        title: $x(t) = C e^(a t), a > 0, a, C in bb("R")$,
        xlabel: $t$,
        lq.plot(x, x.map(x => calc.exp(x)), mark: none),
      ),
      cdiagram(
        title: $x(t) = C e^(a t), a < 0, a, C in bb("R")$,
        xlabel: $t$,
        lq.plot(x, x.map(x => calc.exp(-x)), mark: none),
      ),
    )],
) <fig-real-exp>

=== Periodic Complex Exponential and Sinusoidal Signals

We now consider complex exponential signals of a special form. Let us examine the following signal:
#eqalt(
  "Continuous-time periodic complex exponential: x(t) equals e to the j omega_0 t.",
  $ x(t) = e^(j omega_0 t) $,
)

This signal represents one of the most important functions in signal processing and engineering. The signal is periodic with a period related to the frequency parameter $omega_0$. To understand this periodicity, we require that
$ e^(j omega_0 t) = e^(j omega_0 (t + T)) $
Expanding the right side and using properties of complex exponentials, it follows that for the signal $x(t)$ to be periodic, we must have $e^(j omega_0 T) = 1$. This condition is satisfied when $omega_0 T = 2pi k$ for any integer $k$, giving us the period $T_0 = (2pi)/abs(omega_0)$ for $omega_0 eq.not 0$.

A signal that is closely related to the periodic complex exponential is the _sinusoidal signal_:
#eqalt(
  "Continuous-time sinusoidal signal: x(t) equals A cosine of (omega_0 t plus phi), with amplitude A, angular frequency omega_0, and phase phi.",
  $ x(t) = A cos (omega_0 t + phi) $,
)
where $A$ is the amplitude (determining the signal's peak value), $omega_0$ is the angular frequency in radians per second, and $phi$ is the phase shift. Sinusoidal signals appear in alternating current electrical systems, mechanical vibrations, and acoustic waves. To determine the period of this sinusoidal signal, we seek the smallest positive value $T_0$ that satisfies $x(t) = x(t + T_0)$ for all $t$. Using trigonometric identities, it can be shown that $T_0 = (2 pi)/abs(omega_0)$, which matches the period of the complex exponential with the same frequency parameter.

#let x = lq.linspace(-5, 8, num: 100)
#cdiagram(
    alt: "Plot of the sinusoid x(t) = A cos(omega_0 t + phi), with the value A cos(phi) annotated at t = 0 and the period T = 2 pi / omega_0 marked by a double-ended arrow between two successive peaks.",
    caption: [
      The sinusoid $x(t) = A cos(omega_0 t + phi)$. The phase $phi$ sets the
      value $A cos phi$ at the origin; the period between successive peaks is
      $T = 2 pi \/ omega_0$.
    ],
    title: $x(t) = A cos (omega_0 t + phi)$,
    xlabel: $t$,
    lq.plot(x, x.map(x => 0.5 * calc.cos(1.3 * x - 2.3)), mark: none),
    lq.scatter((0,), (0.5 * calc.cos(-2.3),)),
    lq.place(-0.15, -0.33, align: right)[$A cos(phi)$],
    lq.place(2.7, 0.4, align: left)[$T = (2 pi) / omega_0$],
    lq.line(
      tip: tiptoe.stealth,
      toe: tiptoe.stealth,
      (1.75, 0.5),
      (6.55, 0.5),
    ),
  )

Euler's relation provides the connection between exponential and trigonometric functions:
#theorem("Euler's Relation")[
  #eqalt(
    "Euler's relation: e to the j alpha equals cosine alpha plus j sine alpha.",
    $ e^(j alpha) = cos (alpha) + j sin (alpha) $,
  )
]
Using Euler's relation, we can express any sinusoid in terms of complex exponential signals:
#eqalt(
  "A cosine of (omega_0 t plus phi) equals A times the real part of e to the j (omega_0 t plus phi).",
  $ A cos(omega_0 t + phi) = A Re {e^(j (omega_0 t + phi))} $,
)
and
#eqalt(
  "A sine of (omega_0 t plus phi) equals A times the imaginary part of e to the j (omega_0 t plus phi).",
  $ A sin(omega_0 t + phi) = A Im {e^(j (omega_0 t + phi))} $,
)
These relationships allow us to represent real sinusoidal signals using complex exponentials, simplifying many mathematical operations in signal processing.

=== General Complex Exponential Signals

Having examined real exponentials and purely imaginary exponentials separately, we now consider the most general case where both the amplitude and the exponent can be complex. We examine the general form, which occurs when $C = |C| e^(j theta)$ and $a = r + j omega_0$, where $r$ and $omega_0$ are real numbers.

This general complex exponential combines the exponential growth or decay behavior (controlled by the real part $r$) with oscillatory behavior (controlled by the imaginary part $omega_0$). Using Euler's relation, we can expand this general form:
#eqalt(
  "General complex exponential expansion: C e to the (a t) equals magnitude of C times e to the (r t) times cosine of (omega_0 t plus theta), plus j times magnitude of C times e to the (r t) times sine of (omega_0 t plus theta).",
  $
    C e^(a t) = |C| e^(r t) cos (omega_0 t + theta) + j |C| e^(r t) sin(omega_0 t + theta)
  $,
)

The real part of this expression, $|C| e^(r t) cos (omega_0 t + theta)$, represents a sinusoidal oscillation whose amplitude either grows exponentially (when $r > 0$), decays exponentially (when $r < 0$), or remains constant (when $r = 0$). This type of signal appears in the analysis of damped or growing oscillations, such as the response of an underdamped second-order system or the natural resonance of mechanical structures with energy loss or gain.

#let x = lq.linspace(-3.2, 5.2, num: 220)
#cdiagram(
  alt: "Plot of Re{C e^(a t)} = |C| e^(r t) cos(omega_0 t + theta) for r > 0: a sinusoid bounded above and below by exponentially growing dotted envelopes plus and minus |C| e^(r t).",
  caption: [
    A growing complex exponential, $r > 0$: the oscillation at $omega_0$ stays
    between the dotted envelopes $plus.minus |C| e^(r t)$.
  ],
  title: $Re {C e^(a t)}= |C| e^(r t) cos(omega_0 t + theta); r > 0$,
  xlabel: $t$,
  lq.plot(x, x.map(x => calc.exp(0.3 * x) * calc.cos(5 * x)), mark: none),
  lq.plot(
    x,
    x.map(x => calc.exp(0.3 * x)),
    mark: none,
    stroke: stroke(dash: "dotted"),
  ),
  lq.plot(
    x,
    x.map(x => -calc.exp(0.3 * x)),
    mark: none,
    stroke: stroke(dash: "dotted"),
  ),
)

=== Discrete-Time Complex Exponential and Sinusoidal Signals

The discrete-time analog of the complex exponential signal is given by
#eqalt(
  "Discrete-time complex exponential signal: x[n] equals C times alpha to the n.",
  $ x[n] = C alpha^n $,
)
where $C$ and $alpha$ are complex numbers. This is the fundamental building block for discrete-time signal analysis, just as $C e^(a t)$ is for continuous-time signals.

For the case where both $C$ and $alpha$ are real, we get the discrete-time real exponential sequence. The behavior of this sequence depends on the value of $alpha$: when $|alpha| > 1$, the sequence grows in magnitude, and when $|alpha| < 1$, it decays. Of particular importance is the case $C = 1$, $alpha = e^(j omega_0)$ (so $|alpha| = 1$), which gives
#eqalt(
  "Discrete-time periodic complex exponential: x[n] equals e to the j omega_0 n.",
  $ x[n] = e^(j omega_0 n) $,
)
where $omega_0$ is the discrete-time frequency in radians per sample.

The discrete-time sinusoidal sequence is expressed as
#eqalt(
  "Discrete-time sinusoidal sequence decomposition: A cosine of (omega_0 n plus phi) equals A over 2 times e to the j phi times e to the j omega_0 n, plus A over 2 times e to the minus j phi times e to the minus j omega_0 n.",
  $
    x[n] = A cos (omega_0 n + phi) = A / 2 e^(j phi) e^(j omega_0 n) + A / 2 e^(-j phi) e^(-j omega_0 n)
  $,
)
This representation shows how a real sinusoidal sequence can be decomposed into a sum of two complex exponential sequences, which is fundamental to frequency domain analysis.

#let x = lq.linspace(-2.3, 2.3, num: 10)
#altfig(
  alt: "Two discrete-time stem plots of x[n] = C alpha^n. Left, for |alpha| > 1: stem heights grow rapidly as n increases. Right, for |alpha| < 1: stem heights decay toward zero as n increases.",
  caption: [
    The discrete-time real exponential $x[n] = C alpha^n$, growing for
    $|alpha| > 1$ (left) and decaying for $|alpha| < 1$ (right). It is the
    magnitude of $alpha$, not its sign, that decides which.
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      lq.diagram(
        title: $x[n] = C alpha^n, |alpha| > 1, alpha, C in bb("R")$,
        height: 3cm,
        ylim: (-2, 11),
        xlabel: $n$,
        lq.stem(x, x.map(x => calc.exp(x))),
      ),
      lq.diagram(
        title: $x[n] = C alpha^n, |alpha| < 1, alpha, C in bb("R")$,
        height: 3cm,
        ylim: (-2, 11),
        xlabel: $n$,
        lq.stem(x, x.map(x => calc.exp(-x))),
      ),
    )],
)

=== General Discrete-Time Complex Exponential Signals

We now examine the discrete-time analog. If we write $C$ and $alpha$ in polar form, namely $C = |C| e^(j theta)$ and $alpha = |alpha| e^(j omega_0)$, we obtain the discrete-time equivalent of the general complex exponential:
#eqalt(
  "Discrete-time general complex exponential: C alpha to the n equals magnitude of C times magnitude of alpha to the n times cosine of (omega_0 n plus theta), plus j times the same magnitudes times sine of (omega_0 n plus theta).",
  $
    C alpha^n = |C| |alpha|^n cos (omega_0 n + theta) + j |C| |alpha|^n sin (omega_0 n + theta)
  $,
)

This expression shows the discrete-time counterpart to the growing or decaying sinusoidal behavior observed in continuous time. The magnitude $|alpha|$ determines whether the sequence grows ($|alpha| > 1$), decays ($|alpha| < 1$), or maintains constant amplitude ($|alpha| = 1$). The discrete frequency $omega_0$ controls the rate of oscillation, while the initial phase $theta$ determines the starting point of the oscillation.

@fig-dt-general-exp illustrates the real part of such a sequence, showing how discrete samples follow an exponentially modulated sinusoidal pattern. The dotted envelope lines show the exponential growth or decay boundary, while the discrete samples oscillate within this envelope. This type of signal appears frequently in the analysis of discrete-time systems, digital filters, and sampled-data control systems.

#let x = lq.linspace(-3.2, 8.5, num: 220)
#let n = lq.linspace(-3.2, 8.5, num: 70)

#cdiagram(
  alt: "Discrete-time stem plot of Re{C alpha^n} = |C| |alpha|^n cos(omega_0 n + theta) for |alpha| > 1, with samples oscillating inside exponentially growing dotted envelopes.",
  caption: [
    A growing discrete-time complex exponential, $|alpha| > 1$: the samples
    oscillate at $omega_0$ inside the dotted envelopes $plus.minus |C| |alpha|^n$.
  ],
  title: $Re {C alpha^n} = |C| |alpha|^n cos(omega_0 n + theta); |alpha| > 1$,
  xlabel: $n$,
  lq.stem(n, n.map(n => calc.exp(0.3 * n) * calc.cos(2 * n))),
  lq.plot(
    x,
    x.map(x => calc.exp(0.3 * x)),
    mark: none,
    stroke: stroke(dash: "dotted"),
  ),
  lq.plot(
    x,
    x.map(x => -calc.exp(0.3 * x)),
    mark: none,
    stroke: stroke(dash: "dotted"),
  ),
) <fig-dt-general-exp>

=== Periodicity Properties of Discrete-Time Complex Exponentials

In order for the signal $e^(j omega_0 n)$ to be periodic with period $N > 0$, we must have $e^(j omega_0 (n + N)) = e^(j omega_0 n)$, i.e., $omega_0 / (2 pi ) = m / N$ for some integer $m$. In continuous time, as $omega_0$ increases, the signal will oscillate with higher frequency. However, this is _not_ the case in discrete time. Since $n$ is an integer, $e^(j 2 pi n) = 1$, and therefore
$
  e^(j (omega_0 + 2 pi) n) = e^(j omega_0 n) e^(j 2 pi n) = e^(j omega_0 n)
$

In discrete time, the frequency $omega_0 + 2 pi k$ is therefore the _same_ frequency as $omega_0$, for every integer $k$. In continuous time, $e^(j omega_0 t)$ is a distinct signal for each frequency $omega_0$; in discrete time it is not. Thus, in discrete time, frequency need only be considered over one interval of length $2 pi$, such as $0 <= omega_0 < 2 pi$ or $-pi <= omega_0 < pi$.

Now, let us compute the period $N$ for a discrete-time sinusoid:
$
  e^(j omega_0 (n + N)) = e^(j omega_0 n) e^(j omega_0 N) = e^(j omega_0 n)
$
Therefore, we need to have
$
  omega_0 N = 2 pi k => N = k (2 pi) / omega_0
$
Since $N in NN$, the ratio $omega_0 / (2 pi)$ must be rational. If $omega_0 / (2 pi)$ is irrational, the signal is not periodic.

#example("Periodicity of Discrete-Time Complex Exponentials")[
  - $cos ((8 pi n) / 31) => N = k (2 pi)/((8 pi) / 31) = (31 k)/4 => N = 31 " (with " k = 4")"$.
  - $e^(j ((2 pi) / 3) n) + e^(j ((3 pi) / 4) n) => N_1 = 3, N_2 = 8 => N = "lcm"(3, 8) = 24$.
]

=== Sinc Signals

Two closely related definitions are both in common use, namely,

#eqalt(
  "Sampling-function form: sa(t) is defined as sine of t divided by t.",
  $ "sa"(t) = (sin (t))/ t $,
)

and

#eqalt(
  "Normalized sinc function: sinc(t) is defined as sine of pi t divided by pi t.",
  $ "sinc"(t) = (sin (pi t)) / (pi t) $,
)

Both are plotted in @fig-sinc. It is easy to show that
#eqalt(
  "Integral of sa(t) over all real t equals pi.",
  $ integral_(-infinity)^(infinity) "sa"(t) "d"t = pi $,
)

#let x = lq.linspace(-20, 20, num: 420)
#altfig(
  alt: "Two plots. Left: sinc(t) = sin(pi t)/(pi t) on t in [-5, 5], a main lobe of height 1 at t = 0 with decaying side lobes and zero crossings at the integers. Right: sa(t) = sin(t)/t on t in [-15, 15], the same shape with zero crossings at integer multiples of pi.",
  caption: [
    The two conventions side by side. Both have a main lobe of height one at the
    origin; $"sinc"(t)$ (left) crosses zero at every nonzero integer, while
    $"sa"(t)$ (right) crosses zero at every nonzero multiple of $pi$.
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      lq.diagram(
        xlabel: $t$,
        title: $"sinc"(t)$,
        xlim: (-5, 5),
        height: 3.5cm,
        lq.plot(x, x.map(sinc), mark: none),
        lq.place(1.2, -0.1, align: left, plabel[$1$]),
        lq.place(2.2, -0.1, align: left, plabel[$2$]),
        lq.place(3.0, -0.1, align: left)[$dots.c$],
      ),
      lq.diagram(
        xlabel: $t$,
        title: $"sa"(t)$,
        xlim: (-15, 15),
        height: 3.5cm,
        lq.plot(x, x.map(sa), mark: none),
        lq.place(calc.pi + 0.5, -0.1, align: left, plabel[$pi$]),
        lq.place(calc.pi * 2 + 0.1, -0.1, align: left, plabel[$2pi$]),
        lq.place(calc.pi * 3 + 0.1, -0.1, align: left)[$dots.c$],
      ),
    )],
) <fig-sinc>

=== Unit Impulse and Unit Step Functions

==== Discrete-Time Unit Impulse and Unit Step Functions

One of the simplest discrete-time signals is the _unit impulse_ (or _unit sample_), which is _defined_ as
#definition("Unit Impulse and Unit Step")[
  The discrete-time unit impulse function is defined as
  #eqalt(
    "Discrete unit impulse: delta of n is 0 when n is not equal to 0, and 1 when n equals 0.",
    $ delta[n] = cases(0 \, quad n eq.not 0, 1 \, quad n = 0) $,
  )
  The discrete-time unit step function is defined as
  #eqalt(
    "Discrete unit step: u of n is 0 for n less than 0, and 1 for n greater than or equal to 0.",
    $ u[n] = cases(0 \, quad n < 0, 1 \, quad n >= 0) $,
  )
  Both are plotted in @fig-dt-impulse-step.

  #let n = range(-5, 6)
  #altfig(
    alt: "Two stem plots. Left: the discrete unit impulse delta[n], a single stem of height 1 at n = 0 and zero everywhere else. Right: the discrete unit step u[n], stems of height 0 for n < 0 and height 1 for n >= 0.",
    caption: [
      The discrete-time unit impulse $delta[n]$ (left) and unit step $u[n]$
      (right).
    ],
    align(center)[
      #grid(
        columns: (1fr, 1fr),
        column-gutter: 2em,
        lq.diagram(
          title: [$delta[n]$],
          xlabel: $n$,
          ylim: (-0.1, 1.2),
          width: 5cm,
          height: 3cm,
          lq.stem(
            n,
            n.map(n => if n == 0 { 1 } else { 0 }),
            stroke: 2.0pt,
            mark-size: 10pt,
          ),
        ),
        lq.diagram(
          title: [$u[n]$],
          xlabel: $n$,
          ylim: (-0.1, 1.2),
          width: 5cm,
          height: 3cm,
          lq.stem(
            n,
            n.map(n => if n >= 0 { 1 } else { 0 }),
            stroke: 2.0pt,
            mark-size: 10pt,
          ),
        ),
      )],
  ) <fig-dt-impulse-step>
]

There is a close relationship between the discrete-time unit impulse and unit step. In particular, the discrete-time unit impulse is the _first difference_ of the discrete-time step:
#eqalt(
  "First-difference relation: delta of n equals u of n minus u of n minus 1.",
  $ delta[n] = u[n] - u[n-1] $,
)
Conversely, the discrete-time unit step is the _running sum_ of the unit sample, viz.,
#eqalt(
  "Running-sum relation: u of n equals the sum from m equals minus infinity up to n of delta of m.",
  $ u[n] = sum_(m=-infinity)^(n) delta[m] $,
) <runningsum>

Substituting $m = n - k$ in @runningsum, we find that the discrete-time unit step can also be written as
#eqalt(
  "Equivalent form: u of n equals the sum from k equals 0 to infinity of delta of (n minus k).",
  $ u[n] = sum_(k=0)^infinity delta[n-k] $,
)

One interesting fact about the unit impulse is that it can be used to *sample* the value of a signal at time $n = n_0$, i.e.,
#eqalt(
  "Sampling property of the discrete impulse: x of n times delta of (n minus n_0) equals x of n_0 times delta of (n minus n_0).",
  $ x[n] delta[n - n_0] = x[n_0] delta[n - n_0] $,
)

We will see more applications when we discuss sampling later in the course.

==== Continuous-Time Unit Impulse and Unit Step Functions

The continuous-time _unit step function_ $u(t)$ is defined in a manner similar to its discrete-time counterpart, i.e.,

#eqalt(
  "Continuous unit step: u of t is 0 for t less than 0 and 1 for t greater than 0.",
  $ u (t) = cases(0 \, quad t < 0, 1 \, quad t > 0) $,
)

as shown in @fig-ct-step.

#let t = (-1, -0.00001, 0, 0.00001, 2)
#cdiagram(
  alt: "Plot of the continuous unit step u(t): equal to 0 for t < 0 and 1 for t > 0, with a vertical jump at t = 0.",
  caption: [The continuous-time unit step $u(t)$, which is left undefined at $t = 0$.],
  title: [$u(t)$],
  xlabel: $t$,
  ylim: (-0.1, 1.2),
  lq.plot(t, t.map(t => if t > 0 { 1 } else { 0 }), stroke: 1.5pt, mark: none),
  height: 2cm,
  width: 5cm,
) <fig-ct-step>

The continuous-time _unit impulse function_ $delta(t)$ is related to the unit step in a manner analogous to the relationship between the discrete-time unit impulse and step functions. In particular, the continuous-time unit step is the _running integral_ of the unit impulse

#eqalt(
  "Running-integral relation: u of t equals the integral from minus infinity up to t of delta of tau d tau.",
  $ u(t) = integral_(-infinity)^t delta(tau) "d"tau $,
)

In other words, the continuous-time unit impulse can be thought of as the _first derivative_ of the continuous-time unit step, i.e.,

#eqalt(
  "Impulse as derivative: delta of t equals the derivative of u of t with respect to t.",
  $ delta(t) = ("d"u(t)) / ("d"t) $,
)

Consider an approximation to the unit step, $u_Delta (t)$, which rises from the value 0 to the value 1 in a short time interval of length $Delta$. The unit step, of course, changes values instantaneously and thus can be thought of as an idealization of $u_Delta (t)$ for $Delta$ so short that its duration does not matter for any practical purpose. Formally, $u(t)$ is the limit of $u_Delta (t)$ as $Delta arrow 0$. This relationship is shown in @fig-step-approx, together with its derivative $delta_Delta (t) = "d"u_Delta (t) \/ "d"t$.

Note that $delta_Delta (t)$ is a short pulse, of duration $Delta$, and with unit area for any value of $Delta$. As $Delta arrow 0$, $delta_Delta (t)$ becomes narrower and higher, maintaining its unit area. Its limiting form

#eqalt(
  "Limit-definition of the impulse: delta of t equals the limit as Delta goes to 0 of delta_Delta of t.",
  $ delta(t) = lim_(Delta arrow 0) delta_Delta (t) $,
)

can be thought of as an idealization of the short pulse $delta_Delta (t)$ as the duration $Delta$ becomes insignificant.

#let t = (-0.7, -0.01, 0, 0.15, 0.1501, 1)
#altfig(
  alt: "Two plots. Left: the smoothed unit step u_Delta(t), zero for t < 0, rising linearly from 0 to 1 over the interval [0, Delta], then constant at 1. Right: its derivative delta_Delta(t), a rectangular pulse of height 1/Delta supported on [0, Delta] and zero elsewhere, with unit area.",
  caption: [
    The smoothed step $u_Delta (t)$ (left) and its derivative $delta_Delta (t)$
    (right). The pulse has width $Delta$ and height $1 \/ Delta$, so its area is
    one for every $Delta$; the impulse is the limit as $Delta arrow 0$.
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      cdiagram(
        title: [$u_Delta (t)$],
        xlabel: $t$,
        ylim: (-0.1, 1.2),
        lq.plot(
          t,
          t.map(t => if t > 0 { 1 } else { 0 }),
          stroke: 1.5pt,
          mark: none,
        ),
        lq.place(0.1, -0.1, align: left, plabel[$Delta$]),
        lq.place(-0.1, 1.0, align: left, plabel[$1$]),
        height: 3cm,
        width: 6cm,
      ),
      cdiagram(
        title: [$delta_Delta (t) = ("d"u_Delta (t)) / ("d"t)$],
        xlabel: $t$,
        ylim: (-0.1, 1.2),
        lq.place(0.1, -0.1, align: left, plabel[$Delta$]),
        lq.place(-0.2, 1.0, align: left, plabel[$1/Delta$]),
        lq.plot(
          t,
          t.map(t => if t >= 0.1501 or t <= -0.01 { 0 } else { 1 }),
          stroke: 1.5pt,
          mark: none,
        ),
        height: 3cm,
        width: 6cm,
      ),
    )],
) <fig-step-approx>

Similar to the discrete-time case, we have

#eqalt(
  "Equivalent integral forms of u(t): integral from minus infinity up to t of delta of tau d tau, equals the integral from 0 to infinity of delta of (t minus sigma) d sigma.",
  $
    u(t) = integral_(-infinity)^t delta(tau) "d"tau = integral_0^infinity delta(t - sigma) "d"sigma
  $,
)

== Transformations of a Signal

=== Time Shift, Time Reversal and Time Scaling

A very important transformation of the independent variable is a _time shift_, illustrated on the left of @fig-transformations: the two signals $x[n]$ and $x[n-1]$ are identical in shape, but are displaced or shifted relative to each other. A second example of a basic transformation is _time reversal_, depicted in the middle panel. Finally, _time scaling_ is plotted on the right.

#let xx = lq.linspace(-4, 4, num: 9)
#let y = lq.linspace(-3, 5, num: 9)
#let x = lq.linspace(-6, 6, num: 400)
#let t = lq.linspace(-3, 3, num: 500)
#altfig(
  alt: "Three plots. Left, time shift: x[n] (a decreasing line through zero) and its shifted copy x[n-1], identical in shape but displaced one sample to the right. Middle, time reversal: x(t), drawn solid, has a tall peak near t = -2 and a smaller peak near t = 3, and its time-reversed counterpart x(-t), drawn dashed, is the mirror image about the vertical axis. Right, time scaling: a Gaussian-shaped x(t), its expanded form x(t/2) drawn dashed, and its compressed form x(2t) drawn dotted.",
  caption: [
    The three elementary transformations of the independent variable: a time
    shift (left), a time reversal (middle), and a time scaling (right). Only the
    argument changes; the shape of the signal is carried along unaltered.
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 2em,
      lq.diagram(
        xlabel: $n$,
        lq.stem(xx, xx.map(xx => -xx), label: $x[n]$),
        lq.stem(y, y.map(y => -y + 1), label: $x[n-1]$),
        width: 5cm,
        height: 3cm,
      ),
      lq.diagram(
        lq.plot(
          x,
          x.map(x => (
            2.5 * calc.exp(-(x + 1.8) * (x + 1.8) / 0.3)
              + 0.8 * calc.exp(-(x - 3.2) * (x - 3.2) / 0.3)
          )),
          mark: none,
          label: $x(t)$,
        ),
        lq.plot(
          x,
          x.map(x => (
            2.5 * calc.exp(-(-x + 1.8) * (-x + 1.8) / 0.3)
              + 0.8 * calc.exp(-(-x - 3.2) * (-x - 3.2) / 0.3)
          )),
          mark: none,
          stroke: series-stroke(1),
          label: $x(-t)$,
        ),
        legend: (position: left + top),
        ylim: (0, 4),
        xlabel: $t$,
        width: 5cm,
        height: 3cm,
      ),
      lq.diagram(
        lq.plot(
          t,
          t.map(t => 2.5 * calc.exp(-(t) * (t) / 0.5)),
          mark: none,
          label: $x(t)$,
        ),
        lq.plot(
          t,
          t.map(t => 2.5 * calc.exp(-(t / 2) * (t / 2) / 0.5)),
          mark: none,
          stroke: series-stroke(1),
          label: $x(t/2)$,
        ),
        lq.plot(
          t,
          t.map(t => 2.5 * calc.exp(-(t * 2) * (t * 2) / 0.5)),
          mark: none,
          stroke: series-stroke(2),
          label: $x(2t)$,
        ),
        ylim: (0, 5),
        xlabel: $t$,
        width: 5cm,
        height: 3cm,
      ),
    )],
) <fig-transformations>


=== Miscellaneous

- A _periodic_ signal has the property that there is a positive value of $T$ for which $x(t) = x(t + T)$ for all values of $t$.
- A signal is referred to as an _even_ signal if it is identical to its time-reversed counterpart, i.e., $x(-t) = x(t)$ or $x[-n] = x[n]$. The even part of a signal is $x_e (t) = 1 / 2 (x(t) + x(-t))$.
- An _odd_ signal is defined as $x(-t) = -x(t)$ or $x[-n] = -x[n]$. The odd part of a signal is $x_o (t) = 1/2 (x(t) - x(-t))$.

=== Example

#example("Signal Operations")[
  Given the signal $x(t)$ plotted in @fig-x-example, sketch $3/5 x(-5/2 t + 1)$.

  #let t = lq.linspace(-2, 4, num: 1000)
  #let x_func = t => {
    if t < 0 {
      0
    } else if t >= 0 and t <= 1 {
      1
    } else if t > 1 and t <= 2 {
      1 - (t - 1)
    } else {
      0
    }
  }

  #let x_t_plus_1 = t.map(t => x_func(t + 1))
  #let x_neg_t_plus_1 = t.map(t => x_func(-t + 1))
  #let x_5_2_t = t.map(t => x_func(-5 / 2 * t + 1))
  #let x_5_2_t_plus_1 = t.map(t => 3 / 5 * x_func(-5 / 2 * t + 1))

  #cdiagram(
    alt: "Plot of x(t): zero for t < 0, equal to 1 on [0, 1], a linear ramp from 1 down to 0 on [1, 2], and zero for t > 2.",
    caption: [The signal $x(t)$ to be transformed.],
    title: $x(t)$,
    xlabel: [$t$],
    lq.plot(t, t.map(t => x_func(t)), mark: none, stroke: 2pt),
    ylim: (-0.2, 1.2),
    xaxis: (ticks: (-2, -1, 0, 1, 2, 3, 4)),
    yaxis: (ticks: (0, 1)),
    height: 2cm,
    width: 5cm,
  ) <fig-x-example>

  The operations are depicted in @fig-signal-ops, one at a time.

  #let step-panel = (title, ys) => lq.diagram(
    width: 5cm,
    height: 2.5cm,
    title: title,
    xlabel: [$t$],
    xlim: (-2, 4),
    ylim: (-0.2, 1.2),
    xaxis: (ticks: (-2, -1, 0, 1, 2, 3, 4)),
    yaxis: (ticks: (0, 1)),
    lq.plot(t, ys, mark: none, stroke: 2pt),
  )

  #altfig(
    alt: "Four plots read left to right, top to bottom. First, x(t+1): the original signal shifted one unit to the left, supported on [-1, 1]. Second, x(-t+1): that signal time-reversed, with the ramp on the left side. Third, x(-5/2 t + 1): the reversed signal compressed by 5/2, supported on [-0.4, 0.4]. Fourth, 3/5 x(-5/2 t + 1): the final result, compressed, shifted, and scaled to peak at 3/5.",
    caption: [
      The transformation $3\/5 x(-5\/2 t + 1)$ built up one operation at a
      time: shift, then reverse, then scale the time axis, and finally scale the
      amplitude.
    ],
    align(center)[
      #grid(
        columns: 2,
        column-gutter: 5em,
        row-gutter: 1em,
        step-panel([$x(t+1)$], x_t_plus_1),
        step-panel([$x(-t+1)$], x_neg_t_plus_1),
        step-panel([$x(-5/2 t + 1)$], x_5_2_t),
        step-panel([$3/5 x(-5/2 t + 1)$], x_5_2_t_plus_1),
      )],
  ) <fig-signal-ops>
]

== Continuous-Time and Discrete-Time Systems

In many contexts, a _system_ can be interpreted as a process in which input signals are transformed by the system, or cause the system to respond in some way, resulting in other signals as outputs. For example, a high-fidelity system takes a recorded audio signal and generates a reproduction of that signal.

A _continuous-time system_ is a system in which continuous-time input signals are applied and result in continuous-time output signals. Similarly, a _discrete-time system_ transforms discrete-time inputs into discrete-time outputs. Throughout the course, we will often represent the input-output relation of a system by notations such as $x(t) arrow y(t)$ and $x[n] arrow y[n]$, for continuous time and discrete time respectively. They are often depicted as in @fig-block.


#altfig(
  alt: "Two block diagrams. Left: a continuous-time system, where input x(t) enters a block labeled 'system' and its output y(t) leaves on the right. Right: the discrete-time counterpart, with x[n] in and y[n] out.",
  caption: [
    The block-diagram notation for a system, in continuous time (left) and
    discrete time (right).
  ],
  align(center)[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      diagram(
        debug: false,
        node-stroke: 2pt,
        spacing: (15mm, 10mm),
        mark-scale: 150%,
        node((1, 0), "system"),
        edge((0, 0), (1, 0), "->-", label: $x(t)$),
        edge((1, 0), (2, 0), "->-", label: $y(t)$),
      ),
      diagram(
        debug: false,
        node-stroke: 2pt,
        spacing: (15mm, 10mm),
        mark-scale: 150%,
        node((1, 0), "system"),
        edge((0, 0), (1, 0), "->-", label: $x[n]$),
        edge((1, 0), (2, 0), "->-", label: $y[n]$),
      ),
    )],
) <fig-block>

=== Interconnections of Systems

While one can construct a variety of system interconnections, there are several basic ones that are frequently encountered. A _series_ or _cascade_ connection of two systems is illustrated in @fig-cascade.

#altfig(
  alt: "Block diagram of two cascaded systems: x[n] enters system 1, whose output feeds system 2, which then produces y[n].",
  caption: [
    A series, or cascade, connection: the output of system 1 is the input to
    system 2.
  ],
  align(center)[
    #diagram(
      debug: false,
      node-stroke: 2pt,
      spacing: (15mm, 10mm),
      mark-scale: 150%,
      node((1, 0), "system 1"),
      node((2, 0), "system 2"),
      edge((0, 0), (1, 0), "->-", label: $x[n]$),
      edge((1, 0), (2, 0), "->-"),
      edge((2, 0), (3, 0), "->-", label: $y[n]$),
    )
  ],
) <fig-cascade>

It is also possible to have a series-parallel connection, as shown in @fig-series-parallel.

#figure(
  align(center)[
    #diagram(
      debug: false,
      node-stroke: 2pt,
      spacing: (15mm, 10mm),
      mark-scale: 150%,
      let (s1, s2, s3, p) = ((0, 0), (1, 0), (0.5, 1), (2, 0)),
      edge(
        (-2.3, 0),
        (-1.3, 0),
        "r",
        "->-",
        $x[n]$,
        label-pos: 0,
        label-side: center,
      ),
      node(s1, "system 1"),
      node(s2, "system 2"),
      node(s3, "system 3"),
      node(p, $+$, radius: 0.7em, stroke: 1pt),
      edge(s1, s2, "->-"),
      edge(s2, p, "->-"),
      edge((-2, 0), (-1, 0), (-1, 1), s3, "->-"),
      edge(s3, (2, 1)),
      edge((2, 1), p, "->-"),
      edge(p, (2.5, 0), "->-", $y[n]$, label-pos: 2, label-side: center),
    )
  ],
  alt: "Block diagram of a series-parallel interconnection: input x[n] splits into two parallel paths; the upper path passes through system 1 then system 2, the lower path passes through system 3; both paths rejoin to produce y[n].",
  caption: [
    A series-parallel interconnection: the input feeds two paths, which are
    summed to produce the output.
  ],
) <fig-series-parallel>

Another important type of system interconnection is a _feedback interconnection_, an example of which is illustrated in @fig-feedback. Here, the output of system 1 is the input to system 2, while the output of system 2 is fed back and added to the external input to produce the actual input to system 1.

#figure(
  align(center)[
    #diagram(
      debug: false,
      node-stroke: 2pt,
      spacing: (15mm, 10mm),
      mark-scale: 150%,
      node((2, 0), "system 1"),
      node((2, -1), "system 2"),
      node((1, 0), $+$, radius: 0.7em, stroke: 1pt),
      edge((0, 0), (1, 0), "->-", label: $x(t)$),
      edge((2, 0), (3, 0), "->-"),
      edge((3, 0), (4, 0), "->-", label: $y(t)$),
      edge((1, 0), (2, 0), "->-"),
      edge((3, 0), (3, -1), "->-"),
      edge((3, -1), (2, -1), "->-"),
      edge((2, -1), (1, -1), "->-"),
      edge((1, -1), (1, 0), "->-"),
    )
  ],
  alt: "Block diagram of a feedback interconnection: input x(t) is summed with the output of system 2 to form the input to system 1; system 1's output y(t) is also fed back through system 2.",
  caption: [
    A feedback interconnection: the output of system 2 is added to the external
    input, so the input to system 1 depends on its own output.
  ],
) <fig-feedback>

=== Basic System Properties

==== System with and without Memory

#definition("Memoryless")[
  A system is said to be _memoryless_ if its output for each value of the independent variable at a given time is dependent on the input at only that same time.
]

For example, $y[n] = (2 x[n] - x^2 [n])^2$ is memoryless, as the value of $y[n]$ at any particular time $n_0$ depends only on the value of $x[n]$ at that time.

An example of a discrete-time system with memory is an _accumulator_, viz.,
#eqalt(
  "Accumulator: y of n equals the sum from k equals minus infinity up to n of x of k.",
  $ y[n] = sum_(k = -infinity)^(n) x[k] $,
)
and a second example is a _delay_,
#eqalt(
  "Unit delay: y of n equals x of n minus 1.",
  $ y[n] = x[n-1] $,
)

==== Invertibility and Inverse Systems

#definition("Invertibility")[
  A system is said to be _invertible_ if distinct inputs lead to distinct outputs. If a system is invertible, then an _inverse system_ exists that, when cascaded with the original system, yields an output $w[n]$ equal to the input $x[n]$ to the first system.
]

For example, an invertible continuous-time system is $y(t) = 2 x(t)$, for which the inverse system is $w(t) = 1/2 y(t)$.

==== Causality

#definition("Causality")[
  A system is _causal_ if the output at any time depends on values of the input at only the present and past times. Such a system is often referred to as being _nonanticipative_, as the system output does not anticipate future values of the input.
]

The accumulator system, i.e., $y[n] = sum_(k = -infinity)^n x[k]$, is causal, but $y[n] = x[n] - x[n+1]$ and $y(t) = x(t + 1)$ are not. _All_ memoryless systems are causal. An interesting example is this system:

$
  y[n] = x[-n]
$

Note that the output $y[n_0]$ at a positive time $n_0$ depends only on the value of the input signal $x[-n_0]$ at time $-n_0$, which is in the past. However, for $n_0 < 0$, the system output depends on the future value of the input. Hence, the system is not causal.


==== Stability

#definition("Stability")[
  If the input to a _stable_ system is bounded (i.e., if its magnitude does not grow without bound), then the output must be bounded (i.e., cannot diverge). This definition is often referred to as the bounded-input-bounded-output (BIBO) condition.
]

Let us examine two particular systems, namely, $cal("S")_1: y(t) = t x(t)$, and $cal("S")_2: y(t) = e^(x(t))$. For system $cal("S")_1$, a constant input $x(t) = 1$ yields $y(t) = t$, which is unbounded, since no matter what finite constant we pick, $|y(t)|$ will exceed that constant for some $t$. Therefore, $cal("S")_1$ is not stable.

For system $cal("S")_2$, which happens to be stable, we would not be able to find a bounded input that results in an unbounded output. Specifically, let $B > 0$ be real, and let $x(t)$ be an arbitrary signal bounded by $B$, i.e., $|x(t)| < B$ for all $t$. Using the definition of $cal("S")_2$, we then see that if $x(t)$ satisfies $|x(t)|<B$, then $|y(t)|<e^B$. In other words, if any input to $cal("S")_2$ is bounded by an arbitrary positive number $B$, then the corresponding output is guaranteed to be bounded by $e^B$. Thus, $cal("S")_2$ is stable.

Later in this class, we will study linear time-invariant (LTI) systems, whose output is $y[n] = sum_k x[k] h[n-k]$ for an impulse response $h[n]$. If $|x[n]| <= ||x||_infinity$ for all $n$, then
$
  |y[n]| = abs(sum_k x[k] h[n-k]) <= sum_k |x[k]| |h[n-k]| <= ||x||_infinity sum_k |h[n-k]| = ||x||_infinity sum_k |h[k]|
$
so a bounded input gives a bounded output whenever $sum_k |h[k]| < infinity$; the converse also holds.
In the continuous-time case,
$
  integral_(-infinity)^(infinity) |h(tau)| "d"tau < infinity
$
In other words, a discrete-time LTI system is stable if and only if its impulse response is absolutely summable, and a continuous-time LTI system is stable if and only if its impulse response is absolutely integrable.

==== Time Invariance

#definition("Time Invariance")[
  A system is said to be time invariant if a time shift in the input signal results in an identical time shift in the output signal. That is, if $y[n]$ is the output of a discrete-time, time-invariant system when $x[n]$ is the input, then $y[n - n_0]$ is the output when $x[n - n_0]$ is applied.
]

Let us consider the following system $cal("S"): y[n] = n x[n]$. This is a time-varying system. Suppose $x_1[n] = delta [n]$, which yields $y_1[n]$ that is identically 0. However, the input $x_2[n] = delta [n-1]$ yields the output $y_2[n] = delta [n-1]$, which is not a shifted version of $y_1[n]$. We can also show that for $x_3[n] = x[n-n_0]$, the system yields the output $y_3[n] = n x[n-n_0]$, which is not the shifted version of $y[n]$, i.e., $y[n-n_0] = (n-n_0) x[n - n_0] eq.not y_3[n]$.


==== Linearity

#definition("Linearity")[
  A _linear system_, in continuous time or discrete time, is a system that possesses the important property of superposition: if an input consists of the weighted sum of several signals, then the output is the superposition, that is, the weighted sum, of the responses of the system to each signal. More precisely, let $y_1(t)$ be the response of a continuous-time system to an input $x_1(t)$, and let $y_2(t)$ be the output corresponding to the input $x_2(t)$. Then the system is linear if

  - The response to $x_1(t) + x_2(t)$ is $y_1(t) + y_2(t)$.
  - The response to $a x_1(t)$ is $a y_1(t)$, where $a$ is any complex constant.
]

The first of these two properties is known as the _additivity_ property, while the second is known as the _scaling_ or _homogeneity_ property. These two properties defining a linear system can be combined into a single statement:

- Continuous time: $a x_1(t) + b x_2(t) arrow a y_1(t) + b y_2(t)$, $forall a, b in CC$.
- Discrete time: $a x_1[n] + b x_2[n] arrow a y_1[n] + b y_2[n]$, $forall a, b in CC$.

#example("Linearity")[
  Let us look at the following two systems. Are these systems linear?
  1. $cal("S")_1: y(t) = t x(t)$
  2. $cal("S")_2: y[n] = 2 x[n] + 3$

  To determine whether or not $cal("S")_1$ is linear, we consider two arbitrary inputs $x_1(t)$ and $x_2(t)$, $x_1(t) arrow y_1(t) = t x_1(t)$ and $x_2(t) arrow y_2(t) = t x_2(t)$. Let $x_3(t)$ be a linear combination of $x_1(t)$ and $x_2(t)$, that is $x_3(t) = a x_1(t) + b x_2(t)$, where $a$ and $b$ are arbitrary scalar constants. If $x_3(t)$ is the input to the system $cal("S")_1$, then the corresponding output may be expressed as $y_3(t) = t x_3(t) = t(a x_1(t) + b x_2(t)) = a y_1(t) + b y_2(t)$. Therefore, system $cal("S")_1$ is linear.

  However, system $cal("S")_2$ is not linear. Suppose $x_1[n] arrow y_1[n] = 2 x_1[n] + 3$ and $x_2[n] arrow y_2[n] = 2 x_2[n] + 3$. However, the response to $x_3[n] = x_1[n] + x_2[n]$ is $y_3[n] = 2 (x_1[n] + x_2[n]) + 3 eq.not y_1[n] + y_2[n]$. Hence, the system $cal("S")_2$ is not linear.
]

// Quiz 1, problem 1 (question/bank.typ, properties_circle(properties_dt_time_varying_sum)).
#example("Testing system properties")[
  #set math.equation(numbering: none)
  Determine if the following system is time-invariant, linear, causal, and/or memoryless. Be sure to _justify_ your answer either by applying the definition of the property, showing a mathematical proof, or giving a counter-example.
  #eqalt(
    "The output at n equals n times the sum of the current and previous input samples.",
    $ y[n] = n (x[n] + x[n-1]) $,
  )

  *Solution.* Take $x[n] = 1$ for all $n$. Delaying this input by one sample leaves it unchanged. The system still gives $2 n$, whereas delaying the original output gives $2(n-1)$. The system is therefore *time varying*.

  The system is *linear* because the factor $n$ distributes over any weighted sum of inputs. It is *causal* because both samples are available at time $n$. It *has memory* because it uses $x[n-1]$.
]

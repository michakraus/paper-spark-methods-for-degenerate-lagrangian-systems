# SPARK Methods for Degenerate Lagrangian Systems

This packages serves to document the examples from the paper *SPARK Methods for Degenerate Lagrangian Systems*. The integrators are implemented in [GeometricIntegrators.jl](https://github.com/JuliaGNI/GeometricIntegrators.jl) in the module `GeometricIntegrators.Integrators.SPARK` and the example problems in [GeometricProblems.jl](https://github.com/JuliaGNI/GeometricProblems.jl).

> The numerical integration of degenerate Lagrangian systems with Specialised Partitioned Additive Runge-Kutta (SPARK) methods is discussed. By introducing conjugate momenta, the Euler-Lagrange equations of degenerate Lagrangians can be recast in the form of index-two differential-algebraic equations subject to a primary constraint in the sense of Dirac. Variational integrators, which solve discrete Euler-Lagrange equations obtained from a variational procedure, might appear to be the natural choice for numerically integrating such systems, but in fact do not preserve the primary constraint and are thus in general unstable. SPARK methods for index-two differential-algebraic equations do preserve the constraint, but in general do not preserve symplecticity and the variational structure of the equations, thus violating important structural properties of Lagrangian systems.
> 
> In this work, existing variational partitioned Runge-Kutta methods for degenerate Lagrangians and SPARK methods for index-two differential-algebraic equations are generalised to fit a common framework. It is shown how these methods fail to either preserve the primary constraint or the noncanonical symplectic structure of the equations. A new family of SPARK methods, projecting on the primary constraint, is presented and conditions for the conservation of the noncanonical symplectic structure are derived. Numerical experiments highlight the favourable properties of the proposed integrators.

## Integrators

* [Definition of the SPARK Methods and Symplecticity Conditions](integrators.md)
* [Example Tableaus](tableaus.md)

## Numerical Examples

### Lotka-Volterra 2d

* [Gauss-Legendre VPRK Methods](lotka-volterra-2d/lotka-volterra-2d-spark-glvprk.md)
* [Gauss-Legendre SPARK Methods](lotka-volterra-2d/lotka-volterra-2d-spark-glspark.md)
* [Gauss-Lobatto SPARK Methods](lotka-volterra-2d/lotka-volterra-2d-spark-lobspark.md)
* [Internal Stage Projection](lotka-volterra-2d/lotka-volterra-2d-spark-pinternal.md)
* [Lobatto Projections • Definition 1](lotka-volterra-2d/lotka-volterra-2d-spark-plobatto1.md)
* [Lobatto Projections • Definition 2](lotka-volterra-2d/lotka-volterra-2d-spark-plobatto2.md)
* [Midpoint Projection](lotka-volterra-2d/lotka-volterra-2d-spark-pmidpoint.md)
* [Symmetric Projection](lotka-volterra-2d/lotka-volterra-2d-spark-psymmetric.md)

### Massless Charged Particle

* [Gauss-Legendre VPRK Methods](massless-charged-particle/massless-charged-particle-spark-glvprk.md)
* [Gauss-Legendre SPARK Methods](massless-charged-particle/massless-charged-particle-spark-glspark.md)
* [Gauss-Lobatto SPARK Methods](massless-charged-particle/massless-charged-particle-spark-lobspark.md)
* [Internal Stage Projection](massless-charged-particle/massless-charged-particle-spark-pinternal.md)
* [Lobatto Projections • Definition 1](massless-charged-particle/massless-charged-particle-spark-plobatto1.md)
* [Lobatto Projections • Definition 2](massless-charged-particle/massless-charged-particle-spark-plobatto2.md)
* [Midpoint Projection](massless-charged-particle/massless-charged-particle-spark-pmidpoint.md)
* [Symmetric Projection](massless-charged-particle/massless-charged-particle-spark-psymmetric.md)

### Guiding-Centre Dynamics in 4d

* [Gauss-Legendre VPRK Methods](guiding-center-4d/guiding-center-4d-spark-glvprk.md)
* [Gauss-Legendre SPARK Methods](guiding-center-4d/guiding-center-4d-spark-glspark.md)
* [Gauss-Lobatto SPARK Methods](guiding-center-4d/guiding-center-4d-spark-lobspark.md)
* [Internal Stage Projection](guiding-center-4d/guiding-center-4d-spark-pinternal.md)
* [Lobatto Projections • Definition 1](guiding-center-4d/guiding-center-4d-spark-plobatto1.md)
* [Lobatto Projections • Definition 2](guiding-center-4d/guiding-center-4d-spark-plobatto2.md)
* [Midpoint Projection](guiding-center-4d/guiding-center-4d-spark-pmidpoint.md)
* [Symmetric Projection](guiding-center-4d/guiding-center-4d-spark-psymmetric.md)

## References

* Michael Kraus. SPARK Methods for Degenerate Lagrangian Systems.

If you use the integrators described in the article above, please cite GeometricIntegrators.jl as

```
@misc{Kraus:2020:GeometricIntegrators,
  title={GeometricIntegrators.jl: Geometric Numerical Integration in Julia},
  author={Kraus, Michael},
  year={2020},
  howpublished={\url{https://github.com/JuliaGNI/GeometricIntegrators.jl}},
  doi={10.5281/zenodo.3648325}
}
```

If you use the figures or implementations provided here, please cite this repository as

```
@misc{Kraus:2020:SPARKMethodsRepo,
  title={Companion Repository to ``{SPARK} Methods for Degenerate {L}agrangian Systems''},
  author={Kraus, Michael},
  year={2020},
  month={11},
  howpublished={\url{https://github.com/michakraus/paper-spark-methods-for-degenerate-lagrangian-systems}},
  doi={10.5281/zenodo.4285904}
}
```

## Figure License

> Copyright (c) Michael Kraus <michael.kraus@ipp.mpg.de>
>
> All figures are licensed under the Creative Commons [CC BY-NC-SA 4.0 License](https://creativecommons.org/licenses/by-nc-sa/4.0/).


## Software License

> Copyright (c) Michael Kraus <michael.kraus@ipp.mpg.de>
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.

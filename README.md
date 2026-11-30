# README
Documentation for the functions provided in the mh-macaws repository.

## Core Scripts


### `metropolis_hastings.m`
Generate samples from an unnormalised target distribution with the Metropolis-Hastings MCMC algorithm

#### Syntax:
```MATLAB
samples = metropolis_hastings(f,x0)
samples = metropolis_hastings(f,x0,n)
samples = metropolis_hastings(f,x0,n,Burnin=b)
samples = metropolis_hastings(f,x0,n,"Burnin",b)
```

#### Arguments
| Argument | Type | Description | Default|
|:---|:---|:---|:---|
| f | function_handle | Target density function |-|
| x0 | double (:,1) (finite) | Initial sample value |-|
| n | double (1,1) (int) | Sample size | 1 |

#### Name-Value Arguments
| Argument | Type | Description | Default |
|:---|:---|:---|:---|
| options.ProposalSampler | function_handle | Proposed distribution sampler | Univariate Normal |
| options.ProposalPDF | function_handle | Proposed distribution PDF | Univariate Normal PDF |
| options.Burnin | double<n (1,1) (int) | Discarded initial samples | 10% of n |

#### Output
| Output | Type | Description |
|:---|:---|:---|
| samples | double (:,n) | A set of n samples generated using the Metropolis-Hastings algorithm

---

### `plot_posterior.m`

Plot the posterior distribution using a histogram and the corresponding target density.

#### Syntax:
```MATLAB
plot_posterior(f,samples)
plot_posterior(f,samples,bins)
plot_posterior(f,samples,bins,Domain=d)
plot_posterior(f,samples,bins,Anchor=a)
plot_posterior(f,samples,bins,Integrate=i)
plot_posterior(f,samples,bins,"Domain",d)
plot_posterior(f,samples,bins,"Anchor",a)
plot_posterior(f,samples,bins,"Integrate",i)
```

#### Arguments
| Argument | Type | Description | Default |
|:---|:---|:---|:---|
| f | function_handle | Prior density function | - |
| samples | double (:,:) | Posterior samples | - |
| bins | double (1,1) (int) | Number of histogram bins | 10 |

#### Name-Value Arguments
| Argument | Type | Description | Default |
|:---|:---|:---|:---|
| options.Domain | double (:,:) | Domain over which to plot the posterior | [0,1] |
| options.Anchor | string (anchor) | Anchor used to determine the scale factor | start |
| options.Integrate | logical (1,1) | Whether to use integration to determine the scale factor | 0 |

---

### `plot_trace.m`

Plot the posterior samples as a trace plot, with the specified quartile percentage.

#### Syntax:
```MATLAB
plot_trace(samples)
plot_trace(samples,quartile)
```

#### Arguments
| Argument | Type | Description | Default |
|:---|:---|:---|:---|
| samples | double (:,1) | Posterior samples | - |
| quartile | double (1,1) | Quartile percentage | 0.25 |

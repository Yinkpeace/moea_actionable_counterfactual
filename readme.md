# Actionable Counterfactual Explanations via Multi-objective Optimization

This repository contains the minimal MATLAB code used to reproduce the Credit
dataset experiment from:

> A. P. Adedigba, O. S. Ajani, and R. Mallipeddi, “Actionable counterfactual
> explanation generation via multi-objective optimization,” *Engineering
> Applications of Artificial Intelligence*, vol. 174, p. 114355, 2026.

The method generates actionable counterfactual explanations with a
multi-objective evolutionary algorithm. Instead of treating causality as an
additional optimization objective, it uses causal feature groups during
offspring generation and mutation. The objectives account for prediction
validity, distance from the original observation, and plausibility.

The accompanying manuscript is available in
[Action_CE__major_revision.pdf](Action_CE__major_revision.pdf).

## Repository contents

```text
.
├── CECR/          Credit problem, data, preprocessing, and trained models
└── ISDEplusMBO/   Multi-objective algorithm and causal mutation operator
```

The main PlatEMO classes are:

- `CECR_ANN` — the Credit counterfactual problem.
- `ISDEplusFP` — the optimization algorithm. Note that the class name differs
  from its containing folder, `ISDEplusMBO`.

## Requirements

- MATLAB
- [PlatEMO](https://github.com/BIMK/PlatEMO)
- Statistics and Machine Learning Toolbox

The supplied `.mat` files contain the trained prediction and Gaussian-process
models used by the Credit example.

> **Current dependency note:** `CECR_ANN.m` calls `repairCR`, and
> `preprocessing_CR.m` calls `trainingPartitions`. These helper functions are
> not currently tracked in this repository or supplied by MATLAB R2025b.
> Copy the versions used in the experimental PlatEMO environment onto the
> MATLAB path before running a clean installation.

## Installation

1. Download or clone PlatEMO.
2. Copy the complete `CECR` folder into PlatEMO's multi-objective problem
   directory.
3. Copy the complete `ISDEplusMBO` folder into PlatEMO's multi-objective
   algorithm directory.

A typical installation therefore looks like:

```text
PlatEMO/
├── Problems/
│   └── Multi-objective optimization/
│       └── CECR/
└── Algorithms/
    └── Multi-objective optimization/
        └── ISDEplusMBO/
```

In PlatEMO versions whose directories are named `Problem/Multiobjective` and
`Algorithm/Multiobjective`, place the folders in those equivalent locations.
Keep every file in each supplied folder together because the MATLAB functions
load the dataset and model files by name.

## Running the Credit example

Start MATLAB in the PlatEMO root directory and launch the PlatEMO GUI:

```matlab
platemo
```

In the GUI:

1. Select `ISDEplusFP` as the algorithm.
2. Select `CECR_ANN` as the problem.
3. Set the desired population size and evaluation budget.
4. Run the experiment.

The same experiment can be launched programmatically:

```matlab
platemo('algorithm', @ISDEplusFP, ...
        'problem',   @CECR_ANN, ...
        'N',         100, ...
        'maxFE',     10000);
```

The preprocessing code randomly partitions the data and selects a test
observation. Set MATLAB's random seed before the command when a repeatable run
is needed:

```matlab
rng(1);
```

## Causal-chain preprocessing

The causal chain is constructed independently from the dataset using Markov
Blanket analysis. After the parent-and-child (PC) sets are identified, the
resulting feature groups are hardcoded in `CECR/preprocessing_CR.m`. The
PlatEMO problem class calls this preprocessing function, and the algorithm uses
the stored groups to select causally related variables during offspring
generation.

The original standalone Markov Blanket analysis code is not included because
it needs to be rewritten. This does **not** prevent the supplied Credit example
from running: the PC sets produced for this dataset are already included in the
preprocessing function.

## Scope

This repository provides the implementation and prepared assets for the Credit
dataset only. The experiments on the other datasets in the paper follow the
same workflow:

1. prepare and encode the dataset;
2. train the prediction and plausibility models;
3. run Markov Blanket analysis independently;
4. hardcode the resulting PC sets in the dataset-specific preprocessing
   function; and
5. define the corresponding PlatEMO problem class and run `ISDEplusFP`.

Dataset-specific feature types, immutable features, bounds, trained models, and
causal groups must be updated when adapting the code to another dataset.

## Citation

If you use this code, please cite:

```bibtex
@article{adedigba2026actionable,
  title     = {Actionable counterfactual explanation generation via multi-objective optimization},
  author    = {Adedigba, Adeyinka P and Ajani, Oladayo S and Mallipeddi, Rammohan},
  journal   = {Engineering Applications of Artificial Intelligence},
  volume    = {174},
  pages     = {114355},
  year      = {2026},
  publisher = {Elsevier}
}
```

PlatEMO should also be acknowledged and cited in accordance with its
documentation.

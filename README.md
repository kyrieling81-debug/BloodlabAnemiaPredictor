# BloodlabAnemiaPredictor

**BloodlabAnemiaPredictor** is an R package providing pre-trained machine
learning models for pairwise prediction of anemia subtypes based on routine
complete blood count (CBC) parameters.

The package is designed to support reproducible clinical research and
methodological studies in hematology.


## Functionality

The package implements pairwise binary classification between clinically
relevant anemia groups:

- Normal control (NC) vs iron deficiency anemia (IDA)
- NC vs thalassemia (TH)
- IDA vs TH
- α-thalassemia vs β-thalassemia

Two model types are available:
- LASSO logistic regression
- Gradient boosting (XGBoost)

Predictions are returned as probabilities with optimized decision cutoffs.


## Installation
devtools::install("BloodlabAnemiaPredictor_0.2.1.tar.gz")

#Usage
##Single-patient prediction
library(BloodlabAnemiaPredictor)

patient <- data.frame(
  RDW = 14.5,
  MCH = 27.1,
  MCV = 82.3
)

res <- predict_diagnosis(
  pair = "NC vs IDA",
  patient = patient,
  model = "lasso"
)

res
summary(res)

## Batch prediction
patients <- data.frame(
  RDW = c(14.5, 16.2, 18.1),
  MCH = c(27.1, 23.4, 21.8),
  MCV = c(82.3, 74.6, 69.5)
)

res <- predict_diagnosis(
  pair = "NC vs IDA",
  patient = patients,
  model = "lasso"
)

summary(res)

# Model Development
LASSO models were trained using penalized logistic regression with
regularization parameters selected by 10-fold cross-validation.

XGBoost models were trained using gradient boosting decision trees.

Decision thresholds were determined using the Youden index on independent
validation datasets.

All models follow a pairwise classification strategy.

# Input Variables and Units
All input parameters must follow the standard clinical units listed below:

| Parameter | Unit     |
| --------- | -------- |
| RBC       | ×10⁹ / L |
| HCT       | %        |
| MCV       | fL       |
| RDW       | %        |
| PLT       | ×10⁹ / L |
| PCT       | %        |
| MPV       | fL       |
| PDW       | %        |
| Hb        | g / L    |
| MCH       | pg       |
| MCHC      | g / L    |
⚠️ Note:
Each diagnostic model automatically selects the required parameters internally.
Users may provide a complete blood count panel, and unused variables will be ignored.

# Model Design Notes
Each model is trained independently for its corresponding diagnostic task.
Only variables with non-zero LASSO coefficients are used during prediction.
The positive class is always defined as the second condition in the pair name (e.g., IDA in NC vs IDA).

# Limitations
The α-thalassemia vs β-thalassemia model may exhibit reduced discriminative
performance due to overlapping hematological features and limited sample size.
Predictions from this model should be interpreted with caution. Further
optimization and validation are planned in future versions.

# Intended Use
This package is intended for:
 · Research use
 · Clinical decision support research
 · Supplementary diagnostic tools in hematology studies
It is not intended to replace clinical judgment.

# Citation
If you use this package in academic work, please cite the corresponding
peer-reviewed article published by the authors describing this R package.


# 👤 Author
Developed by
Kyrie Ling

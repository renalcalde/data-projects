
# 🧠 Sex Differences in Emotional Suppression
> An academic research project exploring the relationship between sex and emotional suppression.

## Project Background
The Midlife in the United States (MIDUS 3): Neuroscience Project, 2017-2022 is a long-running national study of health and aging led by principal investigators Carol D. Ryff and Richard J. Davidson from the University of Wisconsin-Madison. A specialized brain-imaging and neuroscience sub-study collected during the third wave of MIDUS.

This project will use the emotional suppression scores from the study to further explore the relationship between sex and emotional suppression to support our hypothesis that males are
more inclined to suppress their emotions compared to females.

Link to the data source can be found [here](https://www.icpsr.umich.edu/web/NACDA/studies/38862/versions/V2/summary?tenant=icpsr&archive=nacda).

The R script that cleaned and statistical analyzed the data can be found [here](emotional-suppression.R).

Read the full academic paper [here](docs/academic-research-paper.pdf).

View the academic poster [here](docs/academic-poster.png).

## Data Overview & Tools

The data comes from the [Midlife in the United States (MIDUS 3): Neuroscience Project, 2017-2022 (ICPSR 38862)](https://www.icpsr.umich.edu/web/NACDA/studies/38862/versions/V2/summary?tenant=icpsr&archive=nacda) on the National Archive of Computerized Data on Aging (NACDA).

- **Sample**: 170 participants aged 43 to 87 (M = 59.82), of whom 169 had a suppression score and were included in the analysis

- **Measure**: Mean score on the suppression items of the Emotion Regulation Questionnaire (ERQ), rated from 1 (strongly disagree) to 7 (strongly agree), where higher means more suppression

**Tools**: R(Hmisc, ggplot2)

## Executive Summary

### Overview of Findings
**Male participants reported suppressing their emotions more than female participants (4.03 vs. 3.15 on a 7-point scale)**. The difference was statistically significant and fairly large, though it doesn't show why it exists.

### Group Comparison:
- Male participants had a higher suppression score (M = 4.03, SD = 1.08) than female participants (M = 3.15, SD = 1.17).
  
- The difference was statistically significant: t(167) = 5.03, p < .001. The 95% confidence interval [0.59, ∞) means the true difference is likely at least 0.59 points.

- The difference was also large (Cohen's d ≈ 0.78), not just statistically significant.

- The data supports rejecting the null hypothesis.

<br>

<p align="center">
<img src="img/histogram-scores.png" alt="Histogram Scores" width="800">
</p>

### Distribution and Assumptions:
- Male scores fit a normal (bell-shaped) pattern (p = .58), but female scores did not (p = .02).

- Because both groups were fairly large, the t-test should still give reliable results.

<br>

<p align="center">
<img src="img/qq-plot.png" alt="QQ-Plot: Male vs Female">
</p>

## Limitations & Next Steps
- Responses may be biased due to being self-reported. Future studies could pair the questionnaire with behavioral or physiological measures.
  
- Age and other factors weren't controlled for. A regression including them would show whether the sex difference holds.

- The analysis shows a difference but not its cause. Longitudinal data could show how suppression changes over time.

- Participants were 43 to 87 years old, so results may not apply to younger adults. A wider age range would test this.

## Repository Structure
```
emotional-suppression/
│
├── data/                                 # Raw research data
│   └── 38862-0001-Data.rda
│
├── docs/                                 # Academic research paper
│   ├── academic-poster.png
│   └── academic-research-paper.pdf
│
├── img/                                  # Data visualizations
│   ├── histogram-scores.png
│   └── qq-plot.png
│
├── emotional-suppression.R               # Data cleaning and statistical analysis using R
│
└── README.md                             # Project overview
```

# Data Analysis in Psycholinguistics: Corpus and Experimental Data

**Roll No:** 2022114013  
**Assignment:** 3

## Repository Structure
```text
├── data/
│   ├── HDTB_pre_release_version-0.05/    # Hindi Dependency Treebank files
│   ├── iiit_hcu_intra_chunk_v1.conll     # Telugu Dependency Treebank file
│   └── pset_1_data.csv                   # RT dataset for experimental analysis
├── part1.py                              # Python script for Corpus Analysis
├── part2.r                               # R script for Experimental Analysis
├── Report_A3.pdf                         # Final report containing answers and plots
└── README.md                             # Project documentation

```

## Part 1: Corpus Data Analysis (Python)

This section parses `.dat` and `.conll` files to extract and compare dependency distances, top dependency relations, and morphological features between Hindi and Telugu.

### Prerequisites

Make sure you have Python 3.x installed along with the following libraries:

```bash
pip install pandas numpy matplotlib seaborn scipy

```

### How to Run

1. Ensure the `HDTB_pre_release_version-0.05` folder and the Telugu `.conll` file are placed in the correct directory path as specified in the script.
2. Run the script from your terminal:

```bash
python part1.py

```

This will print the statistical outputs (means, medians, Mann-Whitney U test results) to the console and display the comparative histogram for dependency distances.

## Part 2: Experimental Data Analysis (R)

This section uses R to analyze lexical decision reaction times (`RTlexdec`), comparing young vs. old subjects, calculating z-scores, and running t-tests to evaluate the impact of word frequency, initial letters, and phonological complexity.

### Prerequisites

You will need R and RStudio installed, along with the `tidyverse` package:

```r
install.packages("tidyverse")

```

### How to Run

1. Open `part2.r` in RStudio.
2. Ensure `pset_1_data.csv` is in your current working directory.
3. Run the script step-by-step or source the entire file to generate the histograms, boxplots, and t-test console outputs.

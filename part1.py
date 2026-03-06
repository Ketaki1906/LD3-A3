import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from scipy import stats

# 1. Parsing Function
def parse_conll_file(filepath):
    """Parses a CoNLL/dat file and returns a list of token dictionaries."""
    data = []
    with open(filepath, 'r', encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith('#'): continue
            parts = line.split('\t')
            if len(parts) >= 8:
                try:
                    head = int(parts[6])
                    deprel = parts[7]
                    # ID in conll is 1-indexed. Sometimes there are multi-word tokens, 
                    # but we assume simple integer IDs for this basic analysis.
                    token_id = int(parts[0].split('-')[0]) 
                    distance = abs(token_id - head) if head != 0 else 0 # 0 head means root
                    
                    data.append({
                        'id': token_id, 'form': parts[1], 'pos': parts[3],
                        'feats': parts[5], 'head': head, 'deprel': deprel,
                        'distance': distance
                    })
                except ValueError:
                    continue
    return pd.DataFrame(data)

hindi_folder = "HDTB_pre_release_version-0.05/HDTB_pre_release_version-0.05/IntraChunk/CoNLL/utf/conversation/"
hindi_dfs = [parse_conll_file(os.path.join(hindi_folder, f)) for f in os.listdir(hindi_folder) if f.endswith('.dat')]
df_hindi = pd.concat(hindi_dfs, ignore_index=True) if hindi_dfs else pd.DataFrame()

df_telugu = parse_conll_file("iiit_hcu_intra_chunk_v1.conll")

# --- Q1: Compute distribution of dependency distances ---
print("Hindi Dependency Distance: Mean =", df_hindi['distance'].mean(), ", Median =", df_hindi['distance'].median())
print("Telugu Dependency Distance: Mean =", df_telugu['distance'].mean(), ", Median =", df_telugu['distance'].median())

plt.figure(figsize=(10, 5))
sns.histplot(df_hindi[df_hindi['distance'] > 0]['distance'], color='blue', alpha=0.5, binwidth=1, label='Hindi')
sns.histplot(df_telugu[df_telugu['distance'] > 0]['distance'], color='orange', alpha=0.5, binwidth=1, label='Telugu')
plt.xlim(0, 15)
plt.title("Distribution of Dependency Distances")
plt.legend()
plt.show()

# --- Q2: Compare distributions of dependency relations (Top 10) ---
print("\nTop 10 Hindi Relations:\n", df_hindi['deprel'].value_counts().head(10))
print("\nTop 10 Telugu Relations:\n", df_telugu['deprel'].value_counts().head(10))

# --- Q4: Significance Testing for Distance ---
stat, p_val = stats.mannwhitneyu(df_hindi['distance'], df_telugu['distance'], alternative='two-sided')
print(f"\nMann-Whitney U Test for Dependency Distance: U={stat}, p-value={p_val}")

# --- Q5: Extract Morphological Features ---
def extract_feats(df):
    feat_counts = {}
    for feats in df['feats'].dropna():
        if feats == '_' or feats == '': continue
        pairs = feats.split('|')
        for pair in pairs:
            if '-' in pair:
                key, val = pair.split('-', 1)
                feat_counts[key] = feat_counts.get(key, 0) + 1
    return pd.Series(feat_counts).sort_values(ascending=False)

print("\nHindi Top Morphological Features:\n", extract_feats(df_hindi).head(10))
print("\nTelugu Top Morphological Features:\n", extract_feats(df_telugu).head(10))
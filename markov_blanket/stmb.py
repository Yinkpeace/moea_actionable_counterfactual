import numpy as np
from scipy import stats
from sklearn.calibration import LabelEncoder
from sklearn.metrics import mutual_info_score
from npeet import entropy_estimators as ee
from itertools import combinations


import pandas as pd
from sklearn.model_selection import train_test_split

# Mock independence test using mutual information (as a placeholder)
def is_independent(X, Y, Z=None, threshold=1e-3):
    """
    Checks if X and Y are independent given Z (optional).
    If Z is None, perform mutual information between X and Y.
    Otherwise, check conditional independence using a simple mutual info-based approach.
    """
    if Z is None or Z.size == 0:
        # Direct mutual information between X and Y if Z is not provided or empty
        return mutual_info_score(X, Y) < threshold
    else:
        # # Flatten Z to ensure it's 1D before passing to mutual_info_score
        # Z = Z.flatten() if Z.ndim > 1 else Z
        # Conditional independence (simplified mock with mutual info)
        corr = partial_corr(X,Y,Z)
        return abs(corr) < threshold


def partial_corr(X, Y, Z):
    """
    Perform a partial correlation test between X and Y given Z.
    Assumes X, Y, and Z are continuous variables.
    """
    X, Y, Z = np.array(X), np.array(Y), np.array(Z)
    
    # Handle the case where Z is a scalar or empty
    if Z.ndim == 0 or len(Z) == 0:
        # Z is a scalar or empty, just return correlation between X and Y
        corr, _ = stats.pearsonr(X, Y)
        return corr
    elif Z.ndim == 1:
        Z = Z.reshape(-1, 1)
     # Compute Conditional Mutual Information I(X;Y|Z)
    cmi_value = ee.cmi(X, Y, Z)

    # Return the CMI value
    return cmi_value
    

# Function to get the powerset (all subsets) of a set
def powerset(iterable):
    "powerset([1, 2, 3]) --> [(), (1,), (2,), (3,), (1, 2), (1, 3), (2, 3), (1, 2, 3)]"
    s = list(iterable)
    return [set(combo) for r in range(len(s) + 1) for combo in combinations(s, r)]

class STMBAlgorithm:
    def __init__(self, data, threshold=0.05):
        self.data = data
        self.threshold = threshold

    def find_PC_set(self, target):
        """
        Step 1: Identify the parents and children (PC) set of the target node.
        """
        num_variables = self.data.shape[1]
        all_variables = set(range(num_variables))
        PC_set = all_variables - {target}
        sep_sets = {}
        
        # Iteratively refine the PC set
        to_discard = set()
        for size in range(len(PC_set)):
            for subset in combinations(PC_set, size):
                for X in list(PC_set):
                    # Skip self-conditioning checks
                    
                    if X in subset:
                        continue
                    independent = is_independent(self.data[:, X], self.data[:, target], Z=self.data[:, list(subset)])

                    # print(f"Subset of size {size} (X: {X}, Y:{target}, Z: {list(subset)}) -> {independent}")
                    if independent:
                        to_discard.add(X)
                        sep_sets[X] = subset
                # Remove nodes that are found to be independent immediately
                if to_discard:
                    PC_set.difference_update(to_discard)
                    to_discard.clear()  # Reset after removal
        
        return PC_set, sep_sets

    def find_spouses_and_cleanup(self, target, PC_set, sep_sets):
        """
        Step 2: Simultaneously find spouses and remove non-MB descendants.
        """
        spouse_set = set()
        to_remove = set()
        spouse_to_pc = {}
        
        for Y in PC_set.copy():
            for X in range(self.data.shape[1]):
                if X != target and X not in PC_set:
                    sep_set = sep_sets.get(X, set())
                    if not is_independent(self.data[:, X], self.data[:, target], Z=self.data[:, list(set(sep_set).union({Y}))]):
                        if is_independent(self.data[:, Y], self.data[:, target], Z=self.data[:, list(set(sep_set))]):
                            to_remove.add(Y)
                        else:
                            spouse_set.add(X)
                            if Y in spouse_to_pc:
                                spouse_to_pc[Y].add(X)
                            else:
                                spouse_to_pc[Y] = {X}
        
        # Remove descendants from PC_set
        PC_set -= to_remove
        
        return PC_set, spouse_set, spouse_to_pc

    def refine_spouses_and_PC(self, target, PC_set, spouse_set):
        """
        Step 3: Refine the PC and spouse sets to remove false positives.
        """
        # Remove false positives in the spouse set
        for Y in spouse_set.copy():
            test_set = PC_set.union(spouse_set - {Y})
            if is_independent(self.data[:, Y], self.data[:, target], Z=self.data[:, list(test_set)]):
                spouse_set.discard(Y)

        # Remove non-MB descendants in the PC set
        for X in PC_set.copy():
            test_set = PC_set.union(spouse_set - {X})
            if is_independent(self.data[:, X], self.data[:, target], Z=self.data[:, list(test_set)]):
                PC_set.discard(X)

        return PC_set, spouse_set

    def find_MB(self, target):
        """
        Find the Markov Blanket (MB) of the target node.
        """
        # Step 1: Find Parents and Children (PC) set
        PC_set, sep_sets = self.find_PC_set(target)
        
        # Step 2: Find spouses and remove non-MB descendants from PC set
        PC_set, spouse_set, spouse_to_pc = self.find_spouses_and_cleanup(target, PC_set, sep_sets)
        
        # Step 3: Further refine spouse and PC sets
        PC_set, spouse_set = self.refine_spouses_and_PC(target, PC_set, spouse_set)

        # Markov Blanket is the union of PC and spouse sets
        MB = PC_set.union(spouse_set)
        return MB, spouse_to_pc


# Load dataset
df_adult = pd.read_csv('adult.csv').dropna()
df_adult = df_adult.drop(['gender','native-country','race','educational-num', 'fnlwgt'], axis=1)
num_indexes = []
cat_indexes = []

num_columns = ['age', 'capital-gain', 'capital-loss', 'hours-per-week']
cat_columns = ['workclass', 'education', 'marital-status', 'occupation', 'relationship', 'income']
for i in range(df_adult.shape[1]):
    col = df_adult.columns[i]
    if col in num_columns:
        num_indexes.append(i)
    elif col in cat_columns:
        cat_indexes.append(i)

label_encoders = {}
for col in cat_columns:
    encoder = LabelEncoder().fit(df_adult[col])
    label_encoders[col] = encoder
    df_adult[col] = encoder.transform(df_adult[col])

data = df_adult.copy()
data = data.values

# Target node to find the Markov Blanket of
target_node = 9

# Initialize STMB algorithm
stmb = STMBAlgorithm(data)

# Find the Markov Blanket for the target node
MB,spouse_to_pc = stmb.find_MB(target_node)
print(f"Markov Blanket of node {target_node}: {MB}, Spouses to PC {spouse_to_pc}")

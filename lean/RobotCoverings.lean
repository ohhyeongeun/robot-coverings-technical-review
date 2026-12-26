/-
  RobotCoverings.lean
  Formal Verification of Internal Algebraic Invariants for the
  Metal-Framed Robot Covering Selection Model

  Author: Hyeon-Geun Oh (오현근, 吳賢根)
  Affiliation: Department of Land Management, College of Humanities and Social Sciences, Cheongju University,
               Cheongju, Republic of Korea
  ORCID: https://orcid.org/0009-0007-6327-2520
  License: MIT

  SCOPE DISCLAIMER:
  This Lean 4.37.1 module formally verifies INTERNAL logical and algebraic
  invariants of the discrete weighted multi-criteria scoring model (normalized
  weights, non-negativity, boundedness, unanimity, monotonicity, Pareto
  dominance, and illustrative profile-ranking checks). It does NOT prove
  external empirical accuracy, materials-science durability, biocompatibility,
  safety certification, or real-world robotics performance validity.
-/

namespace RobotCoverings

/-- Maximum score per individual evaluation criterion (scaled 0..100). -/
def MAX_CRITERION : Nat := 100

/-- Required sum of normalized integer percentage weights. -/
def WEIGHT_TOTAL : Nat := 100

/-- Six-criterion weight vector for covering selection on metal-framed robots.
    All weights are non-negative integers representing percentages (sum = 100). -/
structure WeightVec where
  safety      : Nat   -- Mechanical compliance, impact attenuation, safe pHRI
  durability  : Nat   -- Tear/wear resistance, environmental & fatigue stability
  repair      : Nat   -- Field replaceability, modularity, or self-healing recovery
  adhesion    : Nat   -- Metal-frame interface & anchoring reliability
  sensing     : Nat   -- Multimodal tactile sensing fidelity
  cost        : Nat   -- Lifecycle cost & maintainability score (higher = better)
deriving Repr, DecidableEq

/-- Six-criterion illustrative evaluation score vector (each entry in 0..100). -/
structure ScoreVec where
  safety      : Nat
  durability  : Nat
  repair      : Nat
  adhesion    : Nat
  sensing     : Nat
  cost        : Nat
deriving Repr, DecidableEq

/-- Sum of all criterion weights. -/
def sumWeights (w : WeightVec) : Nat :=
  w.safety + w.durability + w.repair + w.adhesion + w.sensing + w.cost

/-- A weight vector is normalized when its components sum to 100. -/
def Normalized (w : WeightVec) : Prop :=
  sumWeights w = WEIGHT_TOTAL

/-- A score vector is valid when every criterion score lies in [0, 100]. -/
def ValidScores (s : ScoreVec) : Prop :=
  s.safety ≤ MAX_CRITERION ∧
  s.durability ≤ MAX_CRITERION ∧
  s.repair ≤ MAX_CRITERION ∧
  s.adhesion ≤ MAX_CRITERION ∧
  s.sensing ≤ MAX_CRITERION ∧
  s.cost ≤ MAX_CRITERION

/-- Unnormalized weighted score in [0, 10000] when Normalized w and ValidScores s.
    Dividing by 100 recovers the 0..100 composite index. -/
def weightedScore (w : WeightVec) (s : ScoreVec) : Nat :=
  w.safety * s.safety +
  w.durability * s.durability +
  w.repair * s.repair +
  w.adhesion * s.adhesion +
  w.sensing * s.sensing +
  w.cost * s.cost

/-- Constant score vector assigning `c` to every criterion. -/
def constScore (c : Nat) : ScoreVec :=
  ⟨c, c, c, c, c, c⟩

/-- Componentwise weak dominance (s1 weakly dominated by s2). -/
def LeScores (s1 s2 : ScoreVec) : Prop :=
  s1.safety ≤ s2.safety ∧
  s1.durability ≤ s2.durability ∧
  s1.repair ≤ s2.repair ∧
  s1.adhesion ≤ s2.adhesion ∧
  s1.sensing ≤ s2.sensing ∧
  s1.cost ≤ s2.cost

/-- Scale every criterion score by a non-negative integer factor `k`. -/
def scaleScore (k : Nat) (s : ScoreVec) : ScoreVec :=
  ⟨k * s.safety, k * s.durability, k * s.repair,
   k * s.adhesion, k * s.sensing, k * s.cost⟩

/-- Add two score vectors componentwise. -/
def addScore (s1 s2 : ScoreVec) : ScoreVec :=
  ⟨s1.safety + s2.safety, s1.durability + s2.durability,
   s1.repair + s2.repair, s1.adhesion + s2.adhesion,
   s1.sensing + s2.sensing, s1.cost + s2.cost⟩

/-- Theorem 1: Non-negativity of the weighted score. -/
theorem weightedScore_nonneg (w : WeightVec) (s : ScoreVec) :
    0 ≤ weightedScore w s := by
  exact Nat.zero_le _

/-- Theorem 2: Unanimity / constant-score exact formula. -/
theorem weightedScore_const (w : WeightVec) (c : Nat) :
    weightedScore w (constScore c) = sumWeights w * c := by
  unfold weightedScore constScore sumWeights
  simp only [Nat.add_mul]

/-- Corollary 2a: For normalized weights, a constant score `c` evaluates to `100 * c`. -/
theorem weightedScore_const_normalized (w : WeightVec) (c : Nat) (hw : Normalized w) :
    weightedScore w (constScore c) = WEIGHT_TOTAL * c := by
  rw [weightedScore_const, hw]

/-- Theorem 3: Componentwise monotonicity (Pareto weak dominance implies score dominance). -/
theorem weightedScore_mono (w : WeightVec) (s1 s2 : ScoreVec) (hle : LeScores s1 s2) :
    weightedScore w s1 ≤ weightedScore w s2 := by
  unfold weightedScore
  rcases hle with ⟨h1, h2, h3, h4, h5, h6⟩
  have m1 : w.safety * s1.safety ≤ w.safety * s2.safety := Nat.mul_le_mul_left _ h1
  have m2 : w.durability * s1.durability ≤ w.durability * s2.durability := Nat.mul_le_mul_left _ h2
  have m3 : w.repair * s1.repair ≤ w.repair * s2.repair := Nat.mul_le_mul_left _ h3
  have m4 : w.adhesion * s1.adhesion ≤ w.adhesion * s2.adhesion := Nat.mul_le_mul_left _ h4
  have m5 : w.sensing * s1.sensing ≤ w.sensing * s2.sensing := Nat.mul_le_mul_left _ h5
  have m6 : w.cost * s1.cost ≤ w.cost * s2.cost := Nat.mul_le_mul_left _ h6
  omega

/-- Theorem 4: Strict monotonicity in the safety criterion when its weight is positive. -/
theorem weightedScore_strict_mono_safety
    (w : WeightVec) (s1 s2 : ScoreVec)
    (hw : 0 < w.safety)
    (hle : LeScores s1 s2)
    (hlt : s1.safety < s2.safety) :
    weightedScore w s1 < weightedScore w s2 := by
  unfold weightedScore
  rcases hle with ⟨_, h2, h3, h4, h5, h6⟩
  have m1 : w.safety * s1.safety < w.safety * s2.safety := Nat.mul_lt_mul_of_pos_left hlt hw
  have m2 : w.durability * s1.durability ≤ w.durability * s2.durability := Nat.mul_le_mul_left _ h2
  have m3 : w.repair * s1.repair ≤ w.repair * s2.repair := Nat.mul_le_mul_left _ h3
  have m4 : w.adhesion * s1.adhesion ≤ w.adhesion * s2.adhesion := Nat.mul_le_mul_left _ h4
  have m5 : w.sensing * s1.sensing ≤ w.sensing * s2.sensing := Nat.mul_le_mul_left _ h5
  have m6 : w.cost * s1.cost ≤ w.cost * s2.cost := Nat.mul_le_mul_left _ h6
  omega

/-- Theorem 5: Upper boundedness (composite score ≤ 10000 for valid scores & normalized weights). -/
theorem weightedScore_le_max
    (w : WeightVec) (s : ScoreVec) (hw : Normalized w) (hs : ValidScores s) :
    weightedScore w s ≤ WEIGHT_TOTAL * MAX_CRITERION := by
  have hle : LeScores s (constScore MAX_CRITERION) := hs
  calc
    weightedScore w s ≤ weightedScore w (constScore MAX_CRITERION) :=
      weightedScore_mono w s (constScore MAX_CRITERION) hle
    _ = WEIGHT_TOTAL * MAX_CRITERION :=
      weightedScore_const_normalized w MAX_CRITERION hw

/-- Theorem 6: Homogeneity (positive integer scaling of all scores scales composite score). -/
theorem weightedScore_scale (w : WeightVec) (k : Nat) (s : ScoreVec) :
    weightedScore w (scaleScore k s) = k * weightedScore w s := by
  unfold weightedScore scaleScore
  simp only [Nat.mul_add, Nat.mul_left_comm]

/-- Theorem 7: Additivity across score vectors. -/
theorem weightedScore_add (w : WeightVec) (s1 s2 : ScoreVec) :
    weightedScore w (addScore s1 s2) = weightedScore w s1 + weightedScore w s2 := by
  unfold weightedScore addScore
  simp only [Nat.mul_add]
  omega

/-- Theorem 8: Reflexivity and transitivity of the score ranking preorder. -/
theorem score_ranking_refl (w : WeightVec) (s : ScoreVec) :
    weightedScore w s ≤ weightedScore w s :=
  Nat.le_refl _

theorem score_ranking_trans (w : WeightVec) (s1 s2 s3 : ScoreVec)
    (h12 : weightedScore w s1 ≤ weightedScore w s2)
    (h23 : weightedScore w s2 ≤ weightedScore w s3) :
    weightedScore w s1 ≤ weightedScore w s3 :=
  Nat.le_trans h12 h23

/-- Theorem 9: Zero-score boundary condition. -/
theorem weightedScore_zero_score (w : WeightVec) :
    weightedScore w (constScore 0) = 0 := by
  rw [weightedScore_const]
  simp

/-!
  Illustrative Deployment Profiles & Covering Classes
  NOTE: All numerical scores below are illustrative engineering-rubric values
  matching Table 3 of `paper/paper.tex`, NOT empirical lab benchmark claims.
-/

def profileBalanced : WeightVec :=
  ⟨20, 20, 15, 15, 15, 15⟩

def profileIndustrial : WeightVec :=
  ⟨15, 30, 20, 20, 5, 10⟩

def profileSocialHRI : WeightVec :=
  ⟨30, 10, 15, 15, 20, 10⟩

def profileBiohybridRD : WeightVec :=
  ⟨25, 10, 15, 15, 30, 5⟩

theorem profileBalanced_norm : Normalized profileBalanced := by
  unfold Normalized sumWeights profileBalanced WEIGHT_TOTAL; decide

theorem profileIndustrial_norm : Normalized profileIndustrial := by
  unfold Normalized sumWeights profileIndustrial WEIGHT_TOTAL; decide

theorem profileSocialHRI_norm : Normalized profileSocialHRI := by
  unfold Normalized sumWeights profileSocialHRI WEIGHT_TOTAL; decide

theorem profileBiohybridRD_norm : Normalized profileBiohybridRD := by
  unfold Normalized sumWeights profileBiohybridRD WEIGHT_TOTAL; decide

-- Illustrative covering class scores (0..100 scale, rubric estimates from paper)
def scoreLivingSkin : ScoreVec :=
  ⟨78, 25, 45, 38, 60, 15⟩

def scoreReplaceableElastomer : ScoreVec :=
  ⟨82, 85, 90, 88, 55, 86⟩

def scoreSelfHealingESkin : ScoreVec :=
  ⟨80, 62, 76, 65, 90, 52⟩

def scoreHybridModularESkin : ScoreVec :=
  ⟨86, 78, 84, 80, 85, 68⟩

theorem scoreLivingSkin_valid : ValidScores scoreLivingSkin := by
  unfold ValidScores scoreLivingSkin MAX_CRITERION; decide

theorem scoreReplaceableElastomer_valid : ValidScores scoreReplaceableElastomer := by
  unfold ValidScores scoreReplaceableElastomer MAX_CRITERION; decide

theorem scoreSelfHealingESkin_valid : ValidScores scoreSelfHealingESkin := by
  unfold ValidScores scoreSelfHealingESkin MAX_CRITERION; decide

theorem scoreHybridModularESkin_valid : ValidScores scoreHybridModularESkin := by
  unfold ValidScores scoreHybridModularESkin MAX_CRITERION; decide

-- Exact composite score values verified against Python script and Table 3 of paper.tex
theorem balanced_scores_exact :
    weightedScore profileBalanced scoreReplaceableElastomer = 8125 ∧
    weightedScore profileBalanced scoreHybridModularESkin = 8035 ∧
    weightedScore profileBalanced scoreSelfHealingESkin = 7085 ∧
    weightedScore profileBalanced scoreLivingSkin = 4430 := by decide

theorem industrial_scores_exact :
    weightedScore profileIndustrial scoreReplaceableElastomer = 8475 ∧
    weightedScore profileIndustrial scoreHybridModularESkin = 8015 ∧
    weightedScore profileIndustrial scoreSelfHealingESkin = 6850 ∧
    weightedScore profileIndustrial scoreLivingSkin = 4030 := by decide

theorem social_hri_scores_exact :
    weightedScore profileSocialHRI scoreHybridModularESkin = 8200 ∧
    weightedScore profileSocialHRI scoreReplaceableElastomer = 7940 ∧
    weightedScore profileSocialHRI scoreSelfHealingESkin = 7455 ∧
    weightedScore profileSocialHRI scoreLivingSkin = 5185 := by decide

theorem biohybrid_rd_scores_exact :
    weightedScore profileBiohybridRD scoreHybridModularESkin = 8280 ∧
    weightedScore profileBiohybridRD scoreSelfHealingESkin = 7695 ∧
    weightedScore profileBiohybridRD scoreReplaceableElastomer = 7650 ∧
    weightedScore profileBiohybridRD scoreLivingSkin = 5320 := by decide

-- Verified strict ranking reversals across deployment profiles
theorem balanced_elastomer_beats_hybrid :
    weightedScore profileBalanced scoreReplaceableElastomer >
    weightedScore profileBalanced scoreHybridModularESkin := by decide

theorem industrial_elastomer_beats_hybrid :
    weightedScore profileIndustrial scoreReplaceableElastomer >
    weightedScore profileIndustrial scoreHybridModularESkin := by decide

theorem social_hybrid_beats_elastomer :
    weightedScore profileSocialHRI scoreHybridModularESkin >
    weightedScore profileSocialHRI scoreReplaceableElastomer := by decide

theorem biohybrid_hybrid_beats_eskin :
    weightedScore profileBiohybridRD scoreHybridModularESkin >
    weightedScore profileBiohybridRD scoreSelfHealingESkin := by decide

theorem biohybrid_eskin_beats_elastomer :
    weightedScore profileBiohybridRD scoreSelfHealingESkin >
    weightedScore profileBiohybridRD scoreReplaceableElastomer := by decide

theorem biohybrid_elastomer_beats_living :
    weightedScore profileBiohybridRD scoreReplaceableElastomer >
    weightedScore profileBiohybridRD scoreLivingSkin := by decide

end RobotCoverings

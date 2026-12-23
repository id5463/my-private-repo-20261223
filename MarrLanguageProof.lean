/-!
# Formal Verification of Natural-Language Claims in ООО «МАРР РУССИЯ» Report (2023–2025)

Target entity: ООО «МАРР РУССИЯ» (ИНН 7729409940, ОГРН 1027700248102)
Data source:   RSBU XML format 5.10 (doc date 31.03.2026), GIR BO / FNS RF
Units:         All monetary amounts are in thousands of Russian rubles (тыс. руб.).
Dependencies:  Pure Lean 4 core (`Init`), zero Mathlib dependency.

Scope & Methodological Boundary:
  Lean 4 cannot directly parse or validate arbitrary Russian/Chinese prose semantics
  against the external world. The translation from each natural-language statement
  in the report to its corresponding `Prop` below is an explicit modeling assumption.
  Once formalized, Lean's kernel strictly verifies which claims:
    (A) are logically entailed by the reported numbers,
    (B) are refuted with concrete counterexamples (even under ±0.5 тыс. руб. rounding),
    (C) lack required premises in public data (e.g., undisclosed headcount ССЧ 2025).
-/

namespace MarrRussia

-- ============================================================================
-- 1. Domain Structures (Data Model)
-- ============================================================================

structure CompanyProfile where
  inn            : String
  ogrn           : String
  charterCapital : Nat      -- тыс. руб.
  kaskadPct      : Nat      -- ООО "ТПФ "КАСКАД" ownership %
  starostenkoPct : Nat      -- Старостенко И.В. ownership %
  branchesCount  : Nat      -- EGRUL branches
  headcount2025  : Option Nat -- FNS ССЧ 2025 (none = not publicly disclosed)

structure BalanceSheet where
  year       : Nat
  nonCurr1100 : Int
  curr1200    : Int
  cash1250    : Int
  assets1600  : Int
  equity1300  : Int
  ltLiab1400  : Int
  stLiab1500  : Int
  liabPass1700 : Int

structure IncomeStatement where
  year         : Nat
  rev2110      : Int   -- Выручка
  cogs2120     : Int   -- Себестоимость продаж (negative)
  gross2100    : Int   -- Валовая прибыль
  comm2210     : Int   -- Коммерческие расходы (negative)
  admin2220    : Int   -- Управленческие расходы (negative)
  op2200       : Int   -- Прибыль от продаж
  intRec2320   : Int   -- Проценты к получению
  intPay2330   : Int   -- Проценты к уплате (negative)
  otherInc2340 : Int   -- Прочие доходы
  otherExp2350 : Int   -- Прочие расходы (negative)
  ebt2300      : Int   -- Прибыль до налогообложения
  taxTotal2410 : Int   -- Налог на прибыль (negative)
  taxCurr2411  : Int   -- Текущий налог на прибыль (negative)
  taxDef2412   : Int   -- Отложенный налог на прибыль (negative)
  net2400      : Int   -- Чистая прибыль

structure EquityChange where
  year       : Nat
  openRE     : Int
  netIncome  : Int
  dividends  : Int     -- Cash outflow (negative)
  otherAdj   : Int
  closeRE    : Int

structure CashFlow where
  year        : Nat
  opNet4100   : Int
  invNet4200  : Int
  finNet4300  : Int
  netDelta4400 : Int
  openCash4450 : Int
  fx4490      : Int
  endCash4500 : Int

-- ============================================================================
-- 2. Verified Facts (RSBU XML 5.10, тыс. руб.)
-- ============================================================================

def marrProfile : CompanyProfile :=
  { inn            := "7729409940"
  , ogrn           := "1027700248102"
  , charterCapital := 100000
  , kaskadPct      := 75
  , starostenkoPct := 25
  , branchesCount  := 7
  , headcount2025  := none }

def bs2023 : BalanceSheet :=
  { year         := 2023
  , nonCurr1100  := 4691512
  , curr1200     := 8081644
  , cash1250     := 559823
  , assets1600   := 12773156
  , equity1300   := 7004476
  , ltLiab1400   := 1342772
  , stLiab1500   := 4425908
  , liabPass1700 := 12773156 }

def bs2024 : BalanceSheet :=
  { year         := 2024
  , nonCurr1100  := 1962267
  , curr1200     := 10342567
  , cash1250     := 264363
  , assets1600   := 12304834
  , equity1300   := 7903756
  , ltLiab1400   := 2466889
  , stLiab1500   := 1934189
  , liabPass1700 := 12304834 }

def bs2025 : BalanceSheet :=
  { year         := 2025
  , nonCurr1100  := 1701003
  , curr1200     := 10534136
  , cash1250     := 701316
  , assets1600   := 12235139
  , equity1300   := 8684601
  , ltLiab1400   := 1751054
  , stLiab1500   := 1799484
  , liabPass1700 := 12235139 }

def pnl2024 : IncomeStatement :=
  { year         := 2024
  , rev2110      := 30619090
  , cogs2120     := -24801203
  , gross2100    := 5817887
  , comm2210     := -2401528
  , admin2220    := -1328411
  , op2200       := 2087948
  , intRec2320   := 350697
  , intPay2330   := -492924
  , otherInc2340 := 94867
  , otherExp2350 := -364722
  , ebt2300      := 1675866
  , taxTotal2410 := -376241
  , taxCurr2411  := -338037
  , taxDef2412   := -38118
  , net2400      := 1299625 }

def pnl2025 : IncomeStatement :=
  { year         := 2025
  , rev2110      := 34839757
  , cogs2120     := -28152135
  , gross2100    := 6687622
  , comm2210     := -2792164
  , admin2220    := -1595866
  , op2200       := 2299592
  , intRec2320   := 379211
  , intPay2330   := -411168
  , otherInc2340 := 34222
  , otherExp2350 := -662037
  , ebt2300      := 1639820
  , taxTotal2410 := -458975
  , taxCurr2411  := -438738
  , taxDef2412   := -20237
  , net2400      := 1180845 }

def eq2024 : EquityChange :=
  { year      := 2024
  , openRE    := 6874476
  , netIncome := 1299625
  , dividends := -400000
  , otherAdj  := -345
  , closeRE   := 7773756 }

def eq2025 : EquityChange :=
  { year      := 2025
  , openRE    := 7773756
  , netIncome := 1180845
  , dividends := -400000
  , otherAdj  := 0
  , closeRE   := 8554601 }

def cf2024 : CashFlow :=
  { year         := 2024
  , opNet4100    := 1174588
  , invNet4200   := 384259
  , finNet4300   := -1844522
  , netDelta4400 := -285675
  , openCash4450 := 559823
  , fx4490       := -9785
  , endCash4500  := 264363 }

def cf2025 : CashFlow :=
  { year         := 2025
  , opNet4100    := 1619401
  , invNet4200   := 481582
  , finNet4300   := -1659630
  , netDelta4400 := 441353
  , openCash4450 := 264363
  , fx4490       := -4400
  , endCash4500  := 701316 }

-- ============================================================================
-- 3. Formal Predicates for Natural-Language Claims
-- ============================================================================

def majorityControl (sharePct : Nat) : Prop :=
  sharePct > 50

def totalOwnershipValid (p : CompanyProfile) : Prop :=
  p.kaskadPct + p.starostenkoPct = 100

def balanceIdentity (b : BalanceSheet) : Prop :=
  b.nonCurr1100 + b.curr1200 = b.assets1600 ∧
  b.equity1300 + b.ltLiab1400 + b.stLiab1500 = b.liabPass1700 ∧
  b.assets1600 = b.liabPass1700

def pnlMainChain (p : IncomeStatement) : Prop :=
  p.rev2110 + p.cogs2120 = p.gross2100 ∧
  p.gross2100 + p.comm2210 + p.admin2220 = p.op2200 ∧
  p.op2200 + p.intRec2320 + p.intPay2330 + p.otherInc2340 + p.otherExp2350 = p.ebt2300 ∧
  p.ebt2300 + p.taxTotal2410 = p.net2400

def taxBreakdownMatches (p : IncomeStatement) : Prop :=
  p.taxCurr2411 + p.taxDef2412 = p.taxTotal2410

/-- Scaled by 2 to stay in exact `Int`:
    3 reported line items each rounded to ±0.5 тыс. руб. can differ by at most
    3 * 0.5 = 1.5 тыс. руб. (i.e. `±3` in half-thousand units). -/
def taxWithinHalfUnitRounding (p : IncomeStatement) : Prop :=
  let diff := (p.taxCurr2411 + p.taxDef2412) - p.taxTotal2410
  ; (-3) ≤ 2 * diff ∧ 2 * diff ≤ 3

def equityRollforward (e : EquityChange) : Prop :=
  e.openRE + e.netIncome + e.dividends + e.otherAdj = e.closeRE

def cashFlowReconcilesToBalance (cf : CashFlow) (b : BalanceSheet) : Prop :=
  cf.opNet4100 + cf.invNet4200 + cf.finNet4300 = cf.netDelta4400 ∧
  cf.openCash4450 + cf.netDelta4400 + cf.fx4490 = cf.endCash4500 ∧
  cf.endCash4500 = b.cash1250

def revenueGrows (prev curr : IncomeStatement) : Prop :=
  curr.rev2110 > prev.rev2110

def opProfitGrows (prev curr : IncomeStatement) : Prop :=
  curr.op2200 > prev.op2200

def netProfitGrows (prev curr : IncomeStatement) : Prop :=
  curr.net2400 > prev.net2400

def dividendsCoveredByNetProfit (e : EquityChange) : Prop :=
  e.dividends ≤ 0 ∧ -e.dividends ≤ e.netIncome

/-- Exact cross-multiplied comparison (avoids floating-point approximation):
    `curr.curr1200 / curr.stLiab1500 > prev.curr1200 / prev.stLiab1500`
    assuming positive short-term liabilities. -/
def currentRatioStrictlyHigher (prev curr : BalanceSheet) : Prop :=
  prev.stLiab1500 > 0 ∧ curr.stLiab1500 > 0 ∧
  curr.curr1200 * prev.stLiab1500 > prev.curr1200 * curr.stLiab1500

/-- Exact cross-multiplied comparison:
    `curr.equity1300 / curr.assets1600 > prev.equity1300 / prev.assets1600`
    assuming positive total assets. -/
def autonomyRatioStrictlyHigher (prev curr : BalanceSheet) : Prop :=
  prev.assets1600 > 0 ∧ curr.assets1600 > 0 ∧
  curr.equity1300 * prev.assets1600 > prev.equity1300 * curr.assets1600

def canComputeLaborProductivity (p : CompanyProfile) : Prop :=
  ∃ n : Nat, p.headcount2025 = some n ∧ n > 0

-- ============================================================================
-- 4A. Proved Valid Natural-Language Claims
-- ============================================================================

/-- Claim: «ООО "ТПФ "КАСКАД" possesses absolute majority control (75% > 50%),
    and the total equity stake of disclosed owners sums to 100%.» -/
theorem ownership_claim_holds :
    majorityControl marrProfile.kaskadPct ∧ totalOwnershipValid marrProfile := by
  dsimp [majorityControl, totalOwnershipValid, marrProfile]
  decide

/-- Claim: «The balance sheets for 2023, 2024, and 2025 strictly satisfy
    Assets = Non-Current + Current = Equity + LT Liab + ST Liab = Liabilities.» -/
theorem balances_2023_to_2025_valid :
    balanceIdentity bs2023 ∧ balanceIdentity bs2024 ∧ balanceIdentity bs2025 := by
  dsimp [balanceIdentity, bs2023, bs2024, bs2025]
  decide

/-- Claim: «Core income statement subtotals (gross profit, operating profit,
    EBT, net profit) reconcile exactly in both 2024 and 2025.» -/
theorem pnl_main_chains_valid :
    pnlMainChain pnl2024 ∧ pnlMainChain pnl2025 := by
  dsimp [pnlMainChain, pnl2024, pnl2025]
  decide

/-- Claim: «In 2025, both revenue and operating profit increased year-over-year.» -/
theorem revenue_and_op_profit_grew_2025 :
    revenueGrows pnl2024 pnl2025 ∧ opProfitGrows pnl2024 pnl2025 := by
  dsimp [revenueGrows, opProfitGrows, pnl2024, pnl2025]
  decide

/-- Claim: «Shareholders' equity grew monotonically from 2023 through 2025.» -/
theorem equity_grew_monotonically :
    bs2023.equity1300 < bs2024.equity1300 ∧ bs2024.equity1300 < bs2025.equity1300 := by
  dsimp [bs2023, bs2024, bs2025]
  decide

/-- Claim: «Short-term liquidity (current ratio) improved in 2025 vs. 2024.» -/
theorem current_ratio_improved_2025 :
    currentRatioStrictlyHigher bs2024 bs2025 := by
  dsimp [currentRatioStrictlyHigher, bs2024, bs2025]
  decide

/-- Claim: «Financial autonomy (equity / total assets) improved in 2025 vs. 2024.» -/
theorem autonomy_improved_2025 :
    autonomyRatioStrictlyHigher bs2024 bs2025 := by
  dsimp [autonomyRatioStrictlyHigher, bs2024, bs2025]
  decide

/-- Claim: «Retained earnings roll-forward reconciles exactly in 2024 and 2025.» -/
theorem equity_rollforward_valid :
    equityRollforward eq2024 ∧ equityRollforward eq2025 := by
  dsimp [equityRollforward, eq2024, eq2025]
  decide

/-- Claim: «Annual dividend payouts stayed stable at 400 млн руб. (400 000 тыс. руб.)
    and were strictly covered by net profit in both 2024 and 2025.» -/
theorem dividends_stable_and_covered :
    eq2024.dividends = -400000 ∧
    eq2025.dividends = -400000 ∧
    dividendsCoveredByNetProfit eq2024 ∧
    dividendsCoveredByNetProfit eq2025 := by
  dsimp [dividendsCoveredByNetProfit, eq2024, eq2025]
  decide

/-- Claim: «Cash flow statements reconcile internally and tie out to Balance Sheet
    line 1250 (Cash) in both 2024 and 2025.» -/
theorem cashflow_reconciles_2024_2025 :
    cashFlowReconcilesToBalance cf2024 bs2024 ∧
    cashFlowReconcilesToBalance cf2025 bs2025 := by
  dsimp [cashFlowReconcilesToBalance, cf2024, cf2025, bs2024, bs2025]
  decide

/-- Claim: «In 2025, the income tax breakdown (2411 + 2412) matches line 2410 exactly.» -/
theorem tax_2025_breakdown_exact :
    taxBreakdownMatches pnl2025 := by
  dsimp [taxBreakdownMatches, pnl2025]

/-- Claim: «Net profit declined in 2025 despite higher operating profit, driven by
    sharply higher other expenses (2350) and higher income tax expense (2410).» -/
theorem profit_divergence_2025 :
    pnl2025.op2200 > pnl2024.op2200 ∧
    (-pnl2025.otherExp2350) > (-pnl2024.otherExp2350) ∧
    (-pnl2025.taxTotal2410) > (-pnl2024.taxTotal2410) ∧
    pnl2025.net2400 < pnl2024.net2400 := by
  dsimp [pnl2024, pnl2025]
  decide

-- ============================================================================
-- 4B. Refuted Claims & Concrete Counterexamples
-- ============================================================================

/-- Refutation: «In 2024, current + deferred income tax (2411 + 2412) equals line 2410.»
    This claim is FALSE. -/
theorem tax_2024_claim_refuted :
    ¬ taxBreakdownMatches pnl2024 := by
  dsimp [taxBreakdownMatches, pnl2024]
  decide

/-- Exact magnitude of the 2024 tax disclosure gap: 86 тыс. руб. -/
theorem tax_2024_exact_gap :
    (pnl2024.taxCurr2411 + pnl2024.taxDef2412) - pnl2024.taxTotal2410 = 86 := by
  dsimp [pnl2024]

/-- Refutation of rounding excuse: even if every line item carries ±0.5 тыс. руб.
    rounding uncertainty (max combined error 1.5 тыс. руб.), the 86 тыс. руб. gap
    cannot be explained by rounding. -/
theorem tax_2024_not_rounding_artifact :
    ¬ taxWithinHalfUnitRounding pnl2024 := by
  dsimp [taxWithinHalfUnitRounding, pnl2024]
  decide

/-- Refutation of naive generalization:
    «Whenever revenue grows year-over-year, net profit also grows.»
    Disproved by the concrete 2024→2025 counterexample `(pnl2024, pnl2025)`. -/
theorem revenue_growth_does_not_imply_profit_growth :
    ¬ (∀ prev curr : IncomeStatement,
        revenueGrows prev curr → netProfitGrows prev curr) := by
  intro h
  have hBad := h pnl2024 pnl2025 (by dsimp [revenueGrows, pnl2024, pnl2025]; decide)
  dsimp [netProfitGrows, pnl2024, pnl2025] at hBad
  omega

-- ============================================================================
-- 4C. Explicit Missing-Premise Claims (Epistemic Gap)
-- ============================================================================

/-- Missing premise: «Labor productivity growth for 2025 can be proven from
    public FNS data.» Unprovable because FNS did not publicly disclose ССЧ 2025. -/
theorem labor_productivity_unprovable_from_public_data :
    ¬ canComputeLaborProductivity marrProfile := by
  intro h
  rcases h with ⟨n, hn, _⟩
  simp [marrProfile] at hn

-- ============================================================================
-- 5. Consolidated Audit Certificate
-- ============================================================================

theorem marr_audit_certificate :
    (majorityControl marrProfile.kaskadPct ∧ totalOwnershipValid marrProfile) ∧
    (balanceIdentity bs2023 ∧ balanceIdentity bs2024 ∧ balanceIdentity bs2025) ∧
    (revenueGrows pnl2024 pnl2025 ∧ opProfitGrows pnl2024 pnl2025) ∧
    currentRatioStrictlyHigher bs2024 bs2025 ∧
    autonomyRatioStrictlyHigher bs2024 bs2025 ∧
    taxBreakdownMatches pnl2025 ∧
    ¬ taxBreakdownMatches pnl2024 ∧
    ¬ taxWithinHalfUnitRounding pnl2024 ∧
    ¬ canComputeLaborProductivity marrProfile := by
  refine ⟨ownership_claim_holds, balances_2023_to_2025_valid,
          revenue_and_op_profit_grew_2025, current_ratio_improved_2025,
          autonomy_improved_2025, tax_2025_breakdown_exact,
          tax_2024_claim_refuted, tax_2024_not_rounding_artifact,
          labor_productivity_unprovable_from_public_data⟩

end MarrRussia

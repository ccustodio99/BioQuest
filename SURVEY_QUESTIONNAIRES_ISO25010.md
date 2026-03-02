# BioQuest Survey Questionnaires

SOP- and ISO/IEC 25010:2023-aligned instrument set for:
- Students
- Teachers
- IT Professionals

## 1) Instrument Standard

### 1.1 Response Scale (All Forms)
Use a 5-point Likert scale for Items 1 to 24:
- `5` - Strongly Agree
- `4` - Agree
- `3` - Neutral
- `2` - Disagree
- `1` - Strongly Disagree

### 1.2 ISO Product Quality Dimensions (SOP-focused subset)
- Functional Suitability (FS)
- Performance Efficiency (PE)
- Interaction Capability (IC)
- Reliability (RL)

### 1.3 SOP Reference Codes
- `Q1` - Reliable, user-friendly design and development
- `Q2a` - Application responsiveness and stability
- `Q2b` - Interactive features and gamification
- `Q2c` - User interface and navigation efficiency
- `Q3` - Usability and technical performance feedback
- `Q4` - Improvement priorities (open-ended)

### 1.4 Reverse-Coded Rule
Items marked `(R)` are reverse-coded before computing means:
- `recoded_score = 6 - raw_score`

---

## 2) Student Questionnaire

### 2.1 Demographics (Non-scored)
1. Grade level: `11` / `12` / `Other`
2. Section/Strand: `STEM` / `ABM` / `HUMSS` / `TVL` / `Other`
3. Primary device used for BioQuest: `Android phone` / `iPhone` / `Tablet` / `Other`
4. Prior BioQuest use frequency: `First time` / `1-2 times/week` / `3-4 times/week` / `5+ times/week`

### 2.2 Likert Items (24 items)

#### A. Functional Suitability (FS)
1. `STU_FS_01` - BioQuest includes the biology topics I need in class. `[FS | Q1,Q3]`
2. `STU_FS_02` - Quiz questions match the lesson content I am studying. `[FS | Q1,Q3]`
3. `STU_FS_03` - Explanations after questions help me understand my mistakes. `[FS | Q1,Q3]`
4. `STU_FS_04` - The app features help me complete lesson tasks effectively. `[FS | Q1,Q2b,Q3]`
5. `STU_FS_05` - Station progression helps me study lessons in a logical order. `[FS | Q1,Q3]`
6. `STU_FS_06 (R)` - Important learning tasks are missing in BioQuest. `[FS | Q1,Q3]`

#### B. Performance Efficiency (PE)
7. `STU_PE_01` - Screens open quickly when I move from map to quiz to results. `[PE | Q2a,Q2c,Q3]`
8. `STU_PE_02` - Answer choices respond quickly when I tap them. `[PE | Q2a,Q3]`
9. `STU_PE_03` - The Daily Challenge loads within acceptable time. `[PE | Q2a,Q3]`
10. `STU_PE_04` - BioQuest runs smoothly during normal use on my device. `[PE | Q2a,Q3]`
11. `STU_PE_05` - BioQuest uses device resources efficiently during gameplay. `[PE | Q2a,Q3]`
12. `STU_PE_06 (R)` - Lag often interrupts my quiz progress. `[PE | Q2a,Q3]`

#### C. Interaction Capability (IC)
13. `STU_IC_01` - It is easy to tell what to do on each screen. `[IC | Q1,Q2c,Q3]`
14. `STU_IC_02` - I learned how to use BioQuest quickly. `[IC | Q1,Q3]`
15. `STU_IC_03` - Buttons, labels, and icons are clear. `[IC | Q2c,Q3]`
16. `STU_IC_04` - Game elements motivate me to keep learning. `[IC | Q2b,Q3]`
17. `STU_IC_05` - Prompts and feedback help me recover from mistakes. `[IC | Q1,Q2c,Q3]`
18. `STU_IC_06 (R)` - I often get confused about where to tap next. `[IC | Q2c,Q3]`

#### D. Reliability (RL)
19. `STU_RL_01` - BioQuest remains stable during a full quiz session. `[RL | Q1,Q2a,Q3]`
20. `STU_RL_02` - My scores and stars are saved correctly after each attempt. `[RL | Q1,Q2a,Q3]`
21. `STU_RL_03` - Unlocked stations stay unlocked when I reopen the app. `[RL | Q1,Q2a,Q3]`
22. `STU_RL_04` - Core features work even without internet after installation. `[RL | Q1,Q2a,Q3]`
23. `STU_RL_05` - After closing and reopening, the app returns to a usable state. `[RL | Q1,Q2a,Q3]`
24. `STU_RL_06 (R)` - The app crashes unexpectedly during normal use. `[RL | Q1,Q2a,Q3]`

### 2.3 Open-Ended Item
- `STU_OE_01` - What improvements should be prioritized next for BioQuest? `[Q4]`

---

## 3) Teacher Questionnaire

### 3.1 Demographics (Non-scored)
1. Subject taught: `General Biology` / `Science` / `ICT` / `Other`
2. Years of teaching experience: `<1` / `1-3` / `4-7` / `8-12` / `13+`
3. Digital tool usage in class: `Rarely` / `Sometimes` / `Often` / `Always`
4. BioQuest usage context: `Demo only` / `Guided class activity` / `Independent student use` / `Mixed`

### 3.2 Likert Items (24 items)

#### A. Functional Suitability (FS)
1. `TCH_FS_01` - BioQuest functions support intended General Biology learning objectives. `[FS | Q1,Q3]`
2. `TCH_FS_02` - BioQuest content coverage aligns with the topics I teach. `[FS | Q1,Q3]`
3. `TCH_FS_03` - Scoring and pass/fail outcomes reflect student performance accurately. `[FS | Q1,Q3]`
4. `TCH_FS_04` - Explanations are instructionally useful for student remediation. `[FS | Q1,Q3]`
5. `TCH_FS_05` - Station progression supports structured lesson sequencing. `[FS | Q1,Q3]`
6. `TCH_FS_06 (R)` - Important instructional tasks cannot be performed in BioQuest. `[FS | Q1,Q3]`

#### B. Performance Efficiency (PE)
7. `TCH_PE_01` - BioQuest loads within acceptable time for classroom use. `[PE | Q2a,Q3]`
8. `TCH_PE_02` - Screen transitions are fast enough to maintain lesson flow. `[PE | Q2a,Q2c,Q3]`
9. `TCH_PE_03` - The app performs consistently across student devices in class. `[PE | Q2a,Q3]`
10. `TCH_PE_04` - In-app interactions respond quickly during live facilitation. `[PE | Q2a,Q3]`
11. `TCH_PE_05` - Resource usage does not significantly slow down classroom devices. `[PE | Q2a,Q3]`
12. `TCH_PE_06 (R)` - Response delays make BioQuest impractical for class activities. `[PE | Q2a,Q2c,Q3]`

#### C. Interaction Capability (IC)
13. `TCH_IC_01` - Students can understand the interface with minimal guidance. `[IC | Q1,Q2c,Q3]`
14. `TCH_IC_02` - Navigation structure supports efficient classroom facilitation. `[IC | Q2c,Q3]`
15. `TCH_IC_03` - Visual labels and controls are clear and recognizable. `[IC | Q2c,Q3]`
16. `TCH_IC_04` - Gamified features improve student participation. `[IC | Q2b,Q3]`
17. `TCH_IC_05` - Interface cues help students recover from mistakes. `[IC | Q1,Q2c,Q3]`
18. `TCH_IC_06 (R)` - The interface frequently confuses students during tasks. `[IC | Q2c,Q3]`

#### D. Reliability (RL)
19. `TCH_RL_01` - BioQuest remains operational during a full class session. `[RL | Q1,Q2a,Q3]`
20. `TCH_RL_02` - Student progress is saved consistently and retrievable. `[RL | Q1,Q2a,Q3]`
21. `TCH_RL_03` - App behavior remains stable across repeated sessions. `[RL | Q1,Q2a,Q3]`
22. `TCH_RL_04` - BioQuest is dependable in offline classroom conditions. `[RL | Q1,Q2a,Q3]`
23. `TCH_RL_05` - After interruption, app state is restored without major issues. `[RL | Q1,Q2a,Q3]`
24. `TCH_RL_06 (R)` - Unexpected failures are common during normal classroom use. `[RL | Q1,Q2a,Q3]`

### 3.3 Open-Ended Item
- `TCH_OE_01` - What improvements should be prioritized next for BioQuest? `[Q4]`

---

## 4) IT Professional Questionnaire

### 4.1 Demographics (Non-scored)
1. Primary IT role: `Software Developer` / `QA Engineer` / `System Administrator` / `IT Support` / `Academic IT` / `Other`
2. Years of IT experience: `<1` / `1-3` / `4-7` / `8-12` / `13+`
3. QA/testing background: `None` / `Basic` / `Intermediate` / `Advanced`
4. Mobile platform familiarity: `Android` / `iOS` / `Both`

### 4.2 Likert Items (24 items)

#### A. Functional Suitability (FS)
1. `ITP_FS_01` - BioQuest correctly implements core flows (map, station, quiz, results). `[FS | Q1,Q3]`
2. `ITP_FS_02` - Scoring, stars, and unlock rules are correctly enforced. `[FS | Q1,Q3]`
3. `ITP_FS_03` - Feedback and explanation behavior is functionally correct. `[FS | Q1,Q3]`
4. `ITP_FS_04` - Daily Challenge workflow meets intended functional objectives. `[FS | Q2b,Q3]`
5. `ITP_FS_05` - Learning materials features meet stated functional requirements. `[FS | Q1,Q3]`
6. `ITP_FS_06 (R)` - Required user tasks fail due to missing or incorrect functions. `[FS | Q1,Q3]`

#### B. Performance Efficiency (PE)
7. `ITP_PE_01` - Screen response times are acceptable on mid-range mobile devices. `[PE | Q2a,Q3]`
8. `ITP_PE_02` - Quiz interaction latency is within acceptable limits. `[PE | Q2a,Q3]`
9. `ITP_PE_03` - Resource utilization is efficient for offline-first usage. `[PE | Q2a,Q3]`
10. `ITP_PE_04` - Repeated quiz attempts do not significantly degrade performance. `[PE | Q2a,Q3]`
11. `ITP_PE_05` - Performance remains stable under typical learner workloads. `[PE | Q2a,Q3]`
12. `ITP_PE_06 (R)` - Performance degradation frequently affects normal operation. `[PE | Q2a,Q3]`

#### C. Interaction Capability (IC)
13. `ITP_IC_01` - Information architecture makes primary task paths obvious. `[IC | Q1,Q2c,Q3]`
14. `ITP_IC_02` - Learnability is appropriate for first-time target users. `[IC | Q1,Q3]`
15. `ITP_IC_03` - UI controls support efficient operation with low interaction overhead. `[IC | Q2c,Q3]`
16. `ITP_IC_04` - Error prevention and recovery cues reduce user mistakes. `[IC | Q1,Q2c,Q3]`
17. `ITP_IC_05` - Progression and gamification support sustained engagement. `[IC | Q2b,Q3]`
18. `ITP_IC_06 (R)` - UI behavior often leads to navigation errors or misinterpretation. `[IC | Q2c,Q3]`

#### D. Reliability (RL)
19. `ITP_RL_01` - BioQuest is fault-free in standard usage scenarios. `[RL | Q1,Q2a,Q3]`
20. `ITP_RL_02` - App availability is sufficient for school usage schedules. `[RL | Q1,Q2a,Q3]`
21. `ITP_RL_03` - Local persistence restores progress data correctly after restart. `[RL | Q1,Q2a,Q3]`
22. `ITP_RL_04` - Offline operation is dependable for core functionality. `[RL | Q1,Q2a,Q3]`
23. `ITP_RL_05` - Recovery after interruption preserves a consistent application state. `[RL | Q1,Q2a,Q3]`
24. `ITP_RL_06 (R)` - Crashes or hangs are common during routine operation. `[RL | Q1,Q2a,Q3]`

### 4.3 Open-Ended Item
- `ITP_OE_01` - What improvements should be prioritized next for BioQuest? `[Q4]`

---

## 5) Shared Scoring and Interpretation Guide

## 5.1 Steps
1. Encode each Likert response using the 5 to 1 scale.
2. Reverse-code all `(R)` items:
   - FS reverse item: item 6
   - PE reverse item: item 12
   - IC reverse item: item 18
   - RL reverse item: item 24
3. Compute per-dimension mean:
   - `FS_Mean = average(items 1 to 6)`
   - `PE_Mean = average(items 7 to 12)`
   - `IC_Mean = average(items 13 to 18)`
   - `RL_Mean = average(items 19 to 24)`
4. Compute overall mean:
   - `Overall_Mean = average(FS_Mean, PE_Mean, IC_Mean, RL_Mean)`

## 5.2 Interpretation Bands
- `4.21 to 5.00` - Very High
- `3.41 to 4.20` - High
- `2.61 to 3.40` - Moderate
- `1.81 to 2.60` - Low
- `1.00 to 1.80` - Very Low

## 5.3 Group Reporting Template
For each respondent group, report:
1. Dimension means and interpretation
2. Overall mean and interpretation
3. Top recurring themes from open-ended responses

Suggested reporting table:

| Group | FS Mean | PE Mean | IC Mean | RL Mean | Overall Mean | Interpretation |
|---|---:|---:|---:|---:|---:|---|
| Students |  |  |  |  |  |  |
| Teachers |  |  |  |  |  |  |
| IT Professionals |  |  |  |  |  |  |

---

## 6) SOP-to-ISO Traceability Matrix

| SOP Question | ISO Dimension Coverage in Instrument |
|---|---|
| Q1 - Reliable, user-friendly design | FS, IC, RL |
| Q2a - Responsiveness and stability | PE, RL |
| Q2b - Interactive features and gamification | IC, FS |
| Q2c - UI and navigation efficiency | IC, PE |
| Q3 - Usability and performance feedback | FS, PE, IC, RL |
| Q4 - Improvement priorities | Open-ended item per group |

---

## 7) Analysis Data Template (for spreadsheet/stat software)

Use anonymized respondent IDs only.

```csv
respondent_id,group,demographic_1,demographic_2,demographic_3,demographic_4,item_01,item_02,item_03,item_04,item_05,item_06,item_07,item_08,item_09,item_10,item_11,item_12,item_13,item_14,item_15,item_16,item_17,item_18,item_19,item_20,item_21,item_22,item_23,item_24,open_ended,fs_mean,pe_mean,ic_mean,rl_mean,overall_mean,overall_interpretation
S001,student,11,STEM,Android phone,3-4 times/week,5,4,4,5,4,2,4,5,4,4,4,2,5,4,4,5,4,2,5,4,4,5,4,2,"Improve loading speed in Daily Challenge",4.50,4.17,4.50,4.50,4.42,Very High
```

---

## 8) Instrument QA and Pilot Checklist

### 8.1 Content Validation Checks
- Every item is mapped to exactly one ISO dimension.
- Every SOP question is covered by at least one item cluster.

### 8.2 Instrument Quality Checks
- No double-barreled statements.
- Reading level matches target respondents.
- Exactly one reverse-coded item per dimension.

### 8.3 Pilot Checks
- Conduct pilot with `3 to 5` respondents per group.
- Target completion time: `8 to 12` minutes.
- Revise unclear items based on pilot feedback.

### 8.4 Analysis Readiness Checks
- Confirm reverse-coded items are tagged and recoded correctly.
- Validate formulas with a small sample before full analysis.


---- MODULE Contract ----
\* sync: f1d2de490cd8fc165957e4c5ec43e990958dfa31
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@f1d2de4
\* anchor accepted: verification/model.k:5@f1d2de4
\* anchor post: verification/model.k:5@f1d2de4
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,18,21,33}
Observed == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,18,21,33}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@f1d2de4
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====

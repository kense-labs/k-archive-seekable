---- MODULE Contract ----
\* sync: ab461cb63f35c41dac72b9417c18c964d59ac020
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ab461cb
\* anchor accepted: verification/model.k:5@ab461cb
\* anchor post: verification/model.k:5@ab461cb
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,18,21}
Observed == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,18,21}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ab461cb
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

---- MODULE Contract ----
\* sync: 702201c6a7c15c7351c7884f67a4bd2c4d8aa6fa
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@702201c
\* anchor accepted: verification/model.k:5@702201c
\* anchor post: verification/model.k:5@702201c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {11,12,13,14,21,22,23,24,25,26,27,28}
Observed == {11,12,13,14,21,22,23,24,25,26,27,28}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@702201c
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

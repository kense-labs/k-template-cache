---- MODULE Contract ----
\* sync: f5af8a9a7ce2d29bc75057af0a546336e6fa51cf
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@f5af8a9
\* anchor accepted: verification/model.k:5@f5af8a9
\* anchor post: verification/model.k:5@f5af8a9
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,6,16,18,20,22,25,26,27}
Observed == {4,6,16,18,20,22,25,26,27}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@f5af8a9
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

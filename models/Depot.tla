----------------------------- MODULE Depot -----------------------------
EXTENDS Naturals

CONSTANTS Limit, Capacity
VARIABLES issued, waiting, packed, delivered
vars == <<issued, waiting, packed, delivered>>

Init ==
    /\ issued = 0
    /\ waiting = 0
    /\ packed = 0
    /\ delivered = 0

Issue ==
    /\ issued < Limit
    /\ waiting + packed < Capacity
    /\ issued' = issued + 1
    /\ waiting' = waiting + 1
    /\ UNCHANGED <<packed, delivered>>

Pack ==
    /\ waiting > 0
    /\ waiting' = waiting - 1
    /\ packed' = packed + 1
    /\ UNCHANGED <<issued, delivered>>

Deliver ==
    /\ packed > 0
    /\ packed' = packed - 1
    /\ delivered' = delivered + 1
    /\ UNCHANGED <<issued, waiting>>

Next == Issue \/ Pack \/ Deliver
SafeSpec == Init /\ [][Next]_vars
FairSpec == SafeSpec /\ WF_vars(Issue) /\ WF_vars(Pack) /\ WF_vars(Deliver)
Bounds == /\ issued \in 0..Limit
          /\ waiting \in 0..Capacity /\ packed \in 0..Capacity
          /\ delivered \in 0..issued
          /\ waiting + packed <= Capacity
          /\ issued = waiting + packed + delivered
Finishes == <>(delivered = Limit)

(* The negative control permits an issue even when capacity is already full. *)
IssueTooMany ==
    /\ issued < Limit
    /\ waiting + packed <= Capacity
    /\ issued' = issued + 1
    /\ waiting' = waiting + 1
    /\ UNCHANGED <<packed, delivered>>
BadSpec == Init /\ [][IssueTooMany \/ Pack \/ Deliver]_vars
=============================================================================

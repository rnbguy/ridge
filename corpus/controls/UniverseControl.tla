---- MODULE UniverseControl ----
EXTENDS RelationUniverse
Words == {<<>>, <<-1>>, <<1>>, <<2>>, <<0,1>>, <<1,1>>, <<1,2>>}
Start == q \in Words /\ r = q /\ Init
Step == r' \in Words /\ Next
====

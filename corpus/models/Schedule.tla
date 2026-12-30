---- MODULE Schedule ----
EXTENDS Integers
\* All total deterministic two-state machines, all starts, three state
\* predicates (forbid 0, forbid 1, allow both) and three action predicates.
VARIABLES
  \* @type: Int;
  zero,
  \* @type: Int;
  one,
  \* @type: Int;
  seed,
  \* @type: Int;
  forbid,
  \* @type: Int;
  policy,
  \* @type: Int;
  depth,
  \* @type: Int;
  value,
  \* @type: Int;
  first,
  \* @type: Int;
  late

Step(v) == IF v = 0 THEN zero ELSE one
Edge(a,b) == (policy = 0) \/ (policy = 1 /\ a # b) \/ (policy = 2 /\ a = b)
Init == /\ zero \in 0..1 /\ one \in 0..1 /\ seed \in 0..1
        /\ forbid \in 0..2 /\ policy \in 0..2
        /\ depth = 0 /\ value = seed
        /\ first = (IF seed = forbid THEN 0 ELSE -1)
        /\ late = -1
Next == /\ depth < 2
        /\ UNCHANGED <<zero,one,seed,forbid,policy>>
        /\ depth' = depth + 1
        /\ value' = Step(value)
        /\ first' = (IF first >= 0 THEN first
                     ELSE IF value' = forbid \/ ~Edge(value,value') THEN depth' ELSE -1)
        \* Deliberate mutant checks the edge source and skips Init.
        /\ late' = (IF late >= 0 THEN late
                    ELSE IF value = forbid \/ ~Edge(value,value') THEN depth' ELSE -1)
Expected == LET a == Step(seed)
                b == Step(a)
            IN IF seed = forbid THEN 0
               ELSE IF depth >= 1 /\ (a = forbid \/ ~Edge(seed,a)) THEN 1
               ELSE IF depth >= 2 /\ (b = forbid \/ ~Edge(a,b)) THEN 2
               ELSE -1
Conformance == first = Expected
Mutant == late = Expected
====

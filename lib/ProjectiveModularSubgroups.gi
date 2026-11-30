InstallMethod(ProjectiveModularSubgroup, [IsPerm, IsPerm], function(sp, tp)
  local G, type, tab, index, l1, l2, l3, l4;

  if not DefinesProjectiveCosetAction(sp, tp) then
    Error("<s> and <t> do not describe the action of the generators S and T on the cosets of a finite-index subgroup of PSL(2,Z)");
  fi;

  type := NewType(FamilyObj(One(SL(2,Integers))),
    IsObject and
    IsAttributeStoringRep and
    IsComponentObjectRep and
    IsFinitelyGeneratedGroup and
    IsDefaultProjectiveModularSubgroup);

  index := Maximum(LargestMovedPoint([sp,tp]), 1);
  l1 := List([1..index], i -> i^(sp));
  l2 := List([1..index], i -> i^(sp^-1));
  l3 := List([1..index], i -> i^(tp));
  l4 := List([1..index], i -> i^(tp^-1));
  tab := [l1, l2, l3, l4];
  StandardizeTable(tab);

  G := Objectify(type, rec(
    s := PermList(tab[1]),
    t := PermList(tab[3])
  ));
  return G;
end);

InstallMethod(ProjectiveModularSubgroupViaRightAction, [IsPerm, IsPerm], function(sp, tp)
  return ProjectiveModularSubgroup(sp, tp);
end);

InstallMethod(ProjectiveModularSubgroupViaLeftAction, [IsPerm, IsPerm], function(sp, tp)
  return ProjectiveModularSubgroup(sp^-1, tp^-1);
end);

InstallMethod(DefinesProjectiveCosetAction, [IsPerm, IsPerm], function(s, t)
  local index;

  # check relations
  if s^2 <> () or (s*t)^3 <> () then return false; fi;

  # check if the generated subgroup acts transitively
  # this check can be quite costly, so we do it last
  index := Maximum(LargestMovedPoint([s, s^-1, t, t^-1]), 1);
  return IsTransitive(Group(s,t), [1..index]);
end);

InstallMethod(SAction, [IsProjectiveModularSubgroup], function(G)
  return G!.s;
end);

InstallMethod(SRightAction, [IsProjectiveModularSubgroup], function(G)
  return G!.s;
end);

InstallMethod(SLeftAction, [IsProjectiveModularSubgroup], function(G)
  return (G!.s)^-1;
end);

InstallMethod(TAction, [IsProjectiveModularSubgroup], function(G)
  return G!.t;
end);

InstallMethod(TRightAction, [IsProjectiveModularSubgroup], function(G)
  return G!.t;
end);

InstallMethod(TLeftAction, [IsProjectiveModularSubgroup], function(G)
  return (G!.t)^-1;
end);

InstallMethod(CosetActionOf, [IsMatrix, IsProjectiveModularSubgroup], function(A, G)
  local w, F2;

  if not A in SL(2, Integers) then
    Error("<A> has to be an element of SL(2,Z)");
  fi;

  # By writing A as a word in S and T we can compute its action on the cosets
  # from the actions of S and T.
  w := STDecomposition(A);
  F2 := FreeGroup(2);
  w := ObjByExtRep(FamilyObj(F2.1), ExtRepOfObj(w));
  return MappedWord(w, [F2.1, F2.2], [SAction(G), TAction(G)]);
end);

InstallMethod(CosetRightActionOf, [IsMatrix, IsProjectiveModularSubgroup], function(A, G)
  return CosetActionOf(A, G);
end);

InstallMethod(CosetLeftActionOf, [IsMatrix, IsProjectiveModularSubgroup], function(A, G)
  return CosetActionOf(A, G)^-1;
end);

InstallMethod(IsMatrixElementOf, [IsMatrix, IsProjectiveModularSubgroup], function(A, G)
  local p;

  if not A in SL(2,Integers) then
    Error("<A> has to be an element of SL(2,Z)");
  fi;

  p := CosetActionOf(A, G);
  return 1^p = 1;
end);
InstallMethod(\in, "for a finite-index subgroup of PSL(2,Z)", [IsElementOfFpGroup, IsProjectiveModularSubgroup], 10000, function(w, G)
  return IsElementOf(w, G);
end);
# Matrices are not elements of PSL(2,Z). Without this method, GAP would silently return false.
InstallMethod(\in, "for a matrix and a finite-index subgroup of PSL(2,Z)", [IsMatrix, IsProjectiveModularSubgroup], 10000, function(A, G)
  Error("<A> is a matrix and not an element of PSL(2,Z), use IsMatrixElementOf(<A>, <G>) to check whether its image lies in <G>");
end);

InstallMethod(IsElementOf, [IsElementOfFpGroup, IsProjectiveModularSubgroup], function(w, G)
  local F2, w2, p;
   F2 := FreeGroup(2);
   w2 := ObjByExtRep(FamilyObj(F2.1), ExtRepOfObj(w));
   p := MappedWord(w2, [F2.1, F2.2], [SAction(G), TAction(G)]);
   return 1^p = 1;
end);

InstallMethod(IsWordElementOf, [IsString, IsProjectiveModularSubgroup], function(w, G)
  local F2, w2, p;
   F2 := FreeGroup("S","T");
	 w2 := ParseRelators(GeneratorsOfGroup(F2), w)[1];
   p := MappedWord(w2, [F2.1, F2.2], [SAction(G), TAction(G)]);
   return 1^p = 1;
end);

InstallMethod(IsSubset, "for two finite-index subgroups of PSL(2,Z)", [IsProjectiveModularSubgroup, IsProjectiveModularSubgroup], function(H, G)
  local gens, g;
  gens := GeneratorsOfGroup(G);
  for g in gens do
    if not g in H then
      return false;
    fi;
  od;
  return true;
end);

InstallMethod(\=, "for two finite-index subgroups of PSL(2,Z)", [IsProjectiveModularSubgroup, IsProjectiveModularSubgroup], function(G, H)
  return (Index(G) = Index(H)) and IsSubset(G, H);
end);

InstallMethod(Index, "for a projective modular subgroup", [IsProjectiveModularSubgroup], function(G)
  local s, t;
  s := SAction(G);
  t := TAction(G);
  return Maximum(LargestMovedPoint([s, s^-1, t, t^-1]), 1);
end);

InstallMethod(IsCongruence, [IsProjectiveModularSubgroup], function(G)
  local L, R, N, e, m, S, c, d, a, b, l, r, s;
  L := TAction(G);
  R := L*SAction(G)*L;
  N := GeneralizedLevel(G);

  e := 1;
  while RemInt(N, 2) <> 1 do
    e := e * 2;
    N := N / 2;
  od;
  m := N;
  N := e*m;

  if e = 1 then # N is odd
    return (R^2*L^(-(1/2 mod N)))^3 = ();
  elif m = 1 then # N is a power of 2
    S := L^20*R^(1/5 mod N)*L^-4*R^-1;
    return (L*R^-1*L)^-1*S*L*R^-1*L = S^-1 and
           S^-1*R*S = R^25 and
           (S*R^5*L*R^-1*L)^3 = ();
  else
    c := ChineseRem([e, m], [0, 1]) mod N;
    d := ChineseRem([e, m], [1, 0]) mod N;
    a := L^c;
    b := R^c;
    l := L^d;
    r := R^d;
    s := l^20*r^(1/5 mod e)*l^-4*r^-1;
    return a*r*a^-1*r^-1 = () and
           (a*b^-1*a)^4 = () and
           (a*b^-1*a)^2 = (b^-1*a)^3 and
           (a*b^-1*a)^2 = (b^2*a^(-(1/2 mod m)))^3 and
           (l*r^-1*l)^-1*s*l*r^-1*l = s^-1 and
           s^-1*r*s = r^25 and
           (l*r^-1*l)^2 = (s*r^5*l*r^-1*l)^3;
  fi;
end);

InstallMethod(RightCosetRepresentatives, [IsProjectiveModularSubgroup], function(G)
  local s, t, F2, PSL2Z, S, T, H, index, coset_table;
  s := SAction(G);
  t := TAction(G);

  F2 := FreeGroup("S", "T");
  S := F2.1;
  T := F2.2;
  PSL2Z := F2 / ParseRelators([S, T], "S^2, (S*T)^3");

  index := Index(G);
  coset_table := [List([1..index], i -> i^(s)), List([1..index], i -> i^(s^-1)), List([1..index], i -> i^(t)), List([1..index], i -> i^(t^-1))];
  H := SubgroupOfWholeGroupByCosetTable(FamilyObj(PSL2Z), coset_table);

  # this is a slicker way to do this without having to explicitly mention a coset
  # table but computing the stabilizer becomes really slow for large (>1000) index
  #hom := GroupHomomorphismByImagesNC(PSL2Z, Group([s,t]), [PSL2Z.1,PSL2Z.2], [s,t]);
  #H := PreImage(hom, Stabilizer(Image(hom), 1));

  return AsList(RightTransversal(PSL2Z, H));
end);

InstallMethod(LeftCosetRepresentatives, [IsProjectiveModularSubgroup], function(G)
  return List(RightCosetRepresentatives(G), Inverse);
end);

InstallOtherMethod(GeneratorsOfGroup, [IsProjectiveModularSubgroup], function(G)
  local s, t, F2, S, T, PSL2Z, coset_table, H, index;

  s := SAction(G);
  t := TAction(G);
  # Since GAP can only reconstruct generators of a group which is given by a coset graph if the
  # group is a subgroup of a finitely presented group, we need a presentation of PSL(2,Z).
  F2 := FreeGroup("S", "T");
  S := F2.S;
  T := F2.T;
  PSL2Z := F2 / ParseRelators([S,T], "S^2, (S*T)^3");

  # In order to compute generators of a subgroup, GAP needs a coset table in terms of generators of the whole
  # group in a specific form. For details, see
  # https://www.gap-system.org/Manuals/doc/ref/chap47.html#X857F239583AFE0B7 and
  # https://www.gap-system.org/Manuals/doc/ref/chap47.html#X7F7F31E47D7F6EF8
  index := Index(G);
  coset_table := [List([1..index], i -> i^(s)), List([1..index], i -> i^(s^-1)), List([1..index], i -> i^(t)), List([1..index], i -> i^(t^-1))];
  H := SubgroupOfWholeGroupByCosetTable(FamilyObj(PSL2Z), coset_table);

  return GeneratorsOfGroup(H);
end);

InstallMethod(GeneralizedLevel, [IsProjectiveModularSubgroup], function(G)
  return Order(TAction(G));
end);

InstallMethod(Cusps, [IsProjectiveModularSubgroup], function(G)
  local t, reps, cycles, relevant_reps, c, MatS, MatT, S, T, F2, cusps;

  t := TAction(G);
  reps := RightCosetRepresentatives(G);
  cycles := Orbits(Group(t), [1..Index(G)]);
  relevant_reps := [];
  for c in cycles do
    Add(relevant_reps, reps[c[1]]);
  od;

  MatS := [[0,-1],[1,0]];
  MatT := [[1,1],[0,1]];
  F2 := FreeGroup("S", "T");
  S := F2.1;
  T := F2.2;

  Apply(relevant_reps, r -> ObjByExtRep(FamilyObj(S), ExtRepOfObj(r)));
  Apply(relevant_reps, r -> MappedWord(r, [S, T], [MatS, MatT]));

  cusps := List(relevant_reps, r -> MoebiusTransformation(r, infinity));
  return cusps;
end);

InstallMethod(CuspWidth, [IsRat, IsProjectiveModularSubgroup], function(c, G)
  local p, q, gcd, g, w, F2, S, T, PSL2Z, reps, r, s, t, k;

  p := NumeratorRat(c);
  q := DenominatorRat(c);
  gcd := Gcdex(q, -p);
  g := [[gcd.coeff1, p], [gcd.coeff2, q]] * [[0,-1], [1,0]];
  w := STDecomposition(g);

  F2 := FreeGroup("S", "T");
  S := F2.1; T := F2.2;
  PSL2Z := F2 / ParseRelators([S,T], "S^2, (S*T)^3");
  w := ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(w)));

  reps := ShallowCopy(RightCosetRepresentatives(G));
  Apply(reps, r -> ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(r))));
  s := SAction(G);
  t := TAction(G);
  k := 1;
  for r in reps do
    if 1^MappedWord(w*r^-1, [PSL2Z.1,PSL2Z.2], [s,t]) = 1 then
      break;
    fi;
    k := k+1;
  od;

  return CycleLength(t, [1..Index(G)], k);
end);
InstallOtherMethod(CuspWidth, [IsInfinity, IsProjectiveModularSubgroup], function(c, G)
  return CycleLength(TAction(G), [1..Index(G)], 1);
end);

InstallMethod(CuspsEquivalent, [IsRat, IsRat, IsProjectiveModularSubgroup], function(c1, c2, G)
  local p1, p2, q1, q2, gcd1, gcd2, g1, g2, w1, w2, F2, S, T, PSL2Z, reps, r, s, t, k1, k2;

  # find a matrix g1 that maps infinity to c1 and express it as a word w1 in S and T
  p1 := NumeratorRat(c1);
  q1 := DenominatorRat(c1);
  gcd1 := Gcdex(q1, -p1);
  g1 := [[gcd1.coeff1, p1], [gcd1.coeff2, q1]] * [[0,-1], [1,0]];
  w1 := STDecomposition(g1);

  # find a matrix g2 that maps infinity to c2 and express it as a word w2 in S and T
  p2 := NumeratorRat(c2);
  q2 := DenominatorRat(c2);
  gcd2 := Gcdex(q2, -p2);
  g2 := [[gcd2.coeff1, p2], [gcd2.coeff2, q2]] * [[0,-1], [1,0]];
  w2 := STDecomposition(g2);

  F2 := FreeGroup("S", "T");
  S := F2.1; T := F2.2;
  PSL2Z := F2 / ParseRelators([S,T], "S^2, (S*T)^3");
  w1 := ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(w1)));
  w2 := ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(w2)));

  reps := ShallowCopy(RightCosetRepresentatives(G));
  Apply(reps, r -> ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(r))));
  s := SAction(G);
  t := TAction(G);

  # find the coset in which w1 lies
  k1 := 1;
  for r in reps do
    if 1^MappedWord(w1*r^-1, [PSL2Z.1,PSL2Z.2], [s,t]) = 1 then
      break;
    fi;
    k1 := k1+1;
  od;

  # find the coset in which w2 lies
  k2 := 1;
  for r in reps do
    if 1^MappedWord(w2*r^-1, [PSL2Z.1,PSL2Z.2], [s,t]) = 1 then
      break;
    fi;
    k2 := k2+1;
  od;

  # c1 and c2 are equivalent modulo G if and only if the cosets in which w1 and w2 lie
  # are in the same cycle of the T-action
  return k2 in Orbit(Group(t), k1);
end);
InstallOtherMethod(CuspsEquivalent, [IsRat, IsInfinity, IsProjectiveModularSubgroup], function(c1, c2, G)
  local p, q, gcd, g, w, F2, S, T, PSL2Z, reps, r, s, t, k;

  p := NumeratorRat(c1);
  q := DenominatorRat(c1);
  gcd := Gcdex(q, -p);
  g := [[gcd.coeff1, p], [gcd.coeff2, q]] * [[0,-1], [1,0]];
  w := STDecomposition(g);

  F2 := FreeGroup("S", "T");
  S := F2.1; T := F2.2;
  PSL2Z := F2 / ParseRelators([S,T], "S^2, (S*T)^3");
  w := ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(w)));

  reps := ShallowCopy(RightCosetRepresentatives(G));
  Apply(reps, r -> ElementOfFpGroup(FamilyObj(One(PSL2Z)), ObjByExtRep(FamilyObj(S), ExtRepOfObj(r))));
  s := SAction(G);
  t := TAction(G);
  k := 1;
  for r in reps do
    if 1^MappedWord(w*r^-1, [PSL2Z.1,PSL2Z.2], [s,t]) = 1 then
      break;
    fi;
    k := k+1;
  od;

  return k in Orbit(Group(t), 1);
end);
InstallOtherMethod(CuspsEquivalent, [IsInfinity, IsRat, IsProjectiveModularSubgroup], function(c1, c2, G)
  return CuspsEquivalent(c2, c1, G);
end);
InstallOtherMethod(CuspsEquivalent, [IsInfinity, IsInfinity, IsProjectiveModularSubgroup], function(c1, c2, G)
  return true;
end);

InstallMethod(CosetRepresentativeOfCusp, [IsRat, IsProjectiveModularSubgroup], function(c, G)
  local t, reps, cycles, relevant_reps, d, MatS, MatT, S, T, F2, r;

  t := TAction(G);
  reps := RightCosetRepresentatives(G);
  cycles := Orbits(Group(t), [1..Index(G)]);
  relevant_reps := [];
  for d in cycles do
    Add(relevant_reps, reps[d[1]]);
  od;

  MatS := [[0,-1],[1,0]];
  MatT := [[1,1],[0,1]];
  F2 := FreeGroup("S", "T");
  S := F2.1;
  T := F2.2;

  Apply(relevant_reps, r -> ObjByExtRep(FamilyObj(S), ExtRepOfObj(r)));

  for r in relevant_reps do
    if CuspsEquivalent(c, MoebiusTransformation(MappedWord(r, [S, T], [MatS, MatT]), infinity), G) then
      return r;
    fi;
  od;
end);
InstallOtherMethod(CosetRepresentativeOfCusp, [IsInfinity, IsProjectiveModularSubgroup], function(c, G)
  return One(FreeGroup(["S", "T"]));
end);

InstallMethod(LiftToSL2ZEven, [IsProjectiveModularSubgroup], function(G)
  return ModularSubgroup(SAction(G), TAction(G));
end);

InstallMethod(LiftToSL2ZOdd, [IsProjectiveModularSubgroup], function(G)
  local n, s, u, i, sl, ul;

  n := Index(G);
  s := SAction(G);

  # Every lift of an element of order 2 in PSL(2,Z) squares to -1. These elements
  # are exactly the conjugates of S, so G contains one of them if and only if s
  # has a fixed point. In that case, there is no odd lift.
  if NrMovedPoints(s) < n then
    return fail;
  fi;

  # SL(2,Z) is generated by S and U = S^-1*T with relations S^4, U^3 and [S^2,U].
  # We construct a double cover of the coset graph of G, where i and i+n are the
  # two points above the coset i. The action of U is lifted trivially, and S is
  # lifted such that S^2 = -1 interchanges i and i+n. In particular, -1 does not
  # fix the point 1, i.e. the resulting subgroup is odd.
  u := s^-1 * TAction(G);
  sl := [];
  ul := [];
  for i in [1..n] do
    ul[i] := i^u;
    ul[i+n] := i^u + n;
    if i < i^s then
      sl[i] := i^s;
      sl[i+n] := i^s + n;
    else
      sl[i] := i^s + n;
      sl[i+n] := i^s;
    fi;
  od;
  sl := PermList(sl);
  ul := PermList(ul);

  return ModularSubgroup(sl, sl * ul);
end);

InstallMethod(IndexModN, [IsProjectiveModularSubgroup, IsPosInt], function(G, N)
  local lift;
  lift := LiftToSL2ZEven(G);
  return IndexModN(lift, N);
end);

InstallMethod(Deficiency, [IsProjectiveModularSubgroup], function(G)
  if IsCongruence(G) then return 1; fi;
  return Index(G) / IndexModN(G, GeneralizedLevel(G));
end);

InstallMethod(Deficiency, [IsProjectiveModularSubgroup, IsPosInt], function(G, N)
  if RemInt(N, GeneralizedLevel(G)) = 0 and IsCongruence(G) then return 1; fi;
  return Index(G) / IndexModN(G, N);
end);

InstallMethod(ConjugateGroup, [IsProjectiveModularSubgroup, IsMatrix], function(G, A)
  local a, s, t;
  a := CosetActionOf(A, G);
  s := SAction(G);
  t := TAction(G);
  return ProjectiveModularSubgroup(a*s*a^-1, a*t*a^-1); # this is A^-1*G*A
  # note that if G = (\sigma_S, \sigma_T) then A^-1*G*A = (\sigma_A*\sigma_S*\sigma_A^-1, \sigma_A*\sigma_T*\sigma_A^-1)
  # but GAP multiplies permutations the other way around
end);

InstallMethod(NormalCore, [IsProjectiveModularSubgroup], function(G)
  local s, t, F2, S, T, PSL2Z, index, m, Sd, core, coset_table;

  s := SAction(G);
  t := TAction(G);

  F2 := FreeGroup("S", "T");
  S := F2.S;
  T := F2.T;
  PSL2Z := F2 / ParseRelators([S,T], "S^2, (S*T)^3");
  S := PSL2Z.1;
  T := PSL2Z.2;

  index := Index(G);
  Sd := SymmetricGroup(index);

  m := GroupHomomorphismByImagesNC(PSL2Z, Sd, [S,T], [s,t]);
  core := Kernel(m);
  coset_table := CosetTableBySubgroup(PSL2Z, core);
  return ProjectiveModularSubgroup(PermList(coset_table[1]), PermList(coset_table[3]));
end);

InstallMethod(QuotientByNormalCore, [IsProjectiveModularSubgroup], function(G)
  local NC, s, t, F2, S, T, PSL2Z, index, coset_table, H;

  NC := NormalCore(G);
  s := SAction(NC);
  t := TAction(NC);

  F2 := FreeGroup("S", "T");
  S := F2.S;
  T := F2.T;
  PSL2Z := F2 / ParseRelators([S,T], "S^2, (S*T)^3");

  index := Index(NC);
  coset_table := [List([1..index], i -> i^(s)), List([1..index], i -> i^(s^-1)), List([1..index], i -> i^(t)), List([1..index], i -> i^(t^-1))];
  H := SubgroupOfWholeGroupByCosetTable(FamilyObj(PSL2Z), coset_table);

  return FactorGroupNC(PSL2Z, H);
end);

InstallMethod(AssociatedCharacterTable, [IsProjectiveModularSubgroup], function(G)
  local F;
  F := QuotientByNormalCore(G);
  return CharacterTable(F);
end);

InstallMethod(Genus, [IsProjectiveModularSubgroup], function(G)
  local n, e2, e3, c;
  n := Index(G);
  e2 := n - NrMovedPoints(SRightAction(G)); # fixed points of s
  e3 := n - NrMovedPoints(SRightAction(G) * TRightAction(G)); # fixed points of s*t
  c := Length(Cycles(TRightAction(G), [1..n])); # number of cusps (or cycles of t)
  return 1 + n/12 - e2/4 - e3/3 - c/2; # Riemann-Hurwitz formula for the covering X(Gamma) -> X(1)
end);

InstallMethod(PrintObj, "for projective modular subgroups", [IsProjectiveModularSubgroup], function(G)
  Print("ProjectiveModularSubgroup( ", SAction(G), ", ", TAction(G)," )");
end);

InstallMethod(ViewObj, "for projective modular subgroups", [IsProjectiveModularSubgroup], function(G)
  Print("<projective modular subgroup of index ", Index(G),">");
end);

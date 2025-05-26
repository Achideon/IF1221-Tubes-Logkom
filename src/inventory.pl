:-dynamic(inv/1). 
:-dynamic(party/2).
inv([[pokeball,-,-],2,3,[pokeball,100,pikachu],5]).
% party(N, Name, HP, ATK, DEF, Level)
party(1, -, -, -, -, -). 
party(2, -, -, -, -, -).
party(3, -, -, -, -, -).
party(4, -, -, -, -, -).
append([],X,X).
append([X|Y],Z,[X|W]) :- append(Y,Z,W). 
remove([],Count,X,[]):-!.
remove([X|Y],Z,Z,L) :- 
    remove(Y,Z+1,Z,L),!.
remove([X|Y],Count,Z,[X|W]) :- 
    Count1 is Count+1,  
    remove(Y,Count1,Z,W). 
count([H|T],Count,Count):-
    T==[],!.
count([H|T],Count,X):-
    T\==[],
    Count1 is Count+1,
    count(T,Count1,X).
jumlahElemen(X):-
    Count is 0, inv(L),count(L,X).
insertPokemon(X):-
    insert([pokeball|X]).
insert(X):-
    inv(L),
    count(L,1,Z),Z > 40,write('mana bisa le'),!.
insert(X):-
    inv(L),
    count(L,1,Z),Z < 41,
    append(L,[X],L1),
    retract(inv(L)),
    assertz(inv(L1)).
del(Idx):-
    inv(L),
    remove(L,1,Idx,X),
    retract(inv(L)),
    assertz(inv(X)).

elmt([H|T],Count,Idx,Res):-
    Idx =:= Count,
    Res = H.
elmt([H|T],Count,Idx,Res):-
    Idx =\= Count, Count2 is Count + 1,
    elmt(T,Count2,Idx,Res).
bukaTas(Idx,Res):-
    Count is 1, inv(L),
    elmt(L,Count,Idx,Res).
switch(Idxpoke,Idxtas):- %belum selesai
    party(Idxpoke,X),
    bukaTas(Idxtas,[pokeball|Poke]),
    retract(party(Idxpoke,X)),
    assertz(party(Idxpoke,Poke)).


    
    
    
    

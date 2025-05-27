:-dynamic(inv/1). 
:-dynamic(party/2).
inv([[pokeball,-,-],potion,heal_potion,[pokeball,100,pikachu]]).

append([],X,X).
append([X|Y],Z,[X|W]) :- append(Y,Z,W). 
remove([],Count,X,[]):-!.
remove([X|Y],Z,Z,L) :- 
    remove(Y,Z+1,Z,L),!.
remove([X|Y],Count,Z,[X|W]) :- 
    Count1 is Count+1,  
    remove(Y,Count1,Z,W). 
count([H|T],Count,X):-
    T==[],X is Count+1,!.
count([H|T],Count,X):-
    T\==[],
    Count1 is Count+1,
    count(T,Count1,X).
jumlahElemen(X):-
    Count is 0, inv(L),count(L,Count,X).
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

heal_partial :-
    inv(L),
    player_pos(X, Y),
    heal_all(L, partial, LHealed),
    retract(inv(L)),
    assertz(inv(LHealed)),
    write('All Pokemon healed by 20% of their max HP.'), nl.

heal :-
    inv(L),
    player_pos(X, Y),
    curr_tile(Tile),
    ( 
        Tile = ' H ' ->
            Mode = full
        ;   
            write('You can\'t heal outside the PokeCenter!'),
            fail
    ),
    heal_all(L, Mode, LHealed),
    retract(inv(L)),
    assertz(inv(LHealed)),
    write('All Pokemon healed to max HP at PokeCenter!'), nl.

heal_all([], _, []).
heal_all([pokemonItem(pokeball, HP, Poke) | Rest], Mode, [pokemonItem(pokeball, NewHP, Poke) | RestHealed]) :-
    hp(Poke, MaxHP),
    ( 
        Mode = full ->
            NewHP = MaxHP
        ; Mode = partial ->
            TempHP is HP + round(0.2 * MaxHP),
            NewHP is min(TempHP, MaxHP)
    ),
    heal_all(Rest, Mode, RestHealed).
heal_all([Other | Rest], Mode, [Other | RestHealed]) :- 
    heal_all(Rest, Mode, RestHealed).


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

printList(X,Y):-X is 40,!.
printList(X,Y):-
    X > Y,
    write(' | '), X1 is X+1,
    printList(X1,Y),!.
printList(X,Y):-
    bukaTas(X,[pokeball,-|T]),
    write(pokeball), 
    write(' | '), X1 is X+1,
    printList(X1,Y),!.
printList(X,Y):-
    bukaTas(X,[pokeball,A,B|T]),
    write(B), 
    write(' | '), X1 is X+1,
    printList(X1,Y),!.
printList(X,Y):-
    bukaTas(X,Res),
    write(Res),
    write(' | '), X1 is X+1,
    printList(X1,Y),!.

printTas:-
    jumlahElemen(X),write('| '),
    printList(1,X).


ganti([[H|Data]|T],Count,Idx,New,[H2|T2]):-
    T==[],Idx =:= Count,
    H==pokeball,
    H2 = [pokeball|New],
    T2=[],!.
ganti([H|T],Count,Idx,New,[H2|T2]):-
    T==[],Idx =:= Count,
    H2 = H,
    T2=[],!.
ganti([H|T],Count,Idx,New,[H2|T2]):-
    T==[],
    H2 = H,
    T2=[],!.
ganti([[H|Data]|T],Count,Idx,New,[H2|T2]):-
    Idx =:= Count,
    H==pokeball,
    Count2 is Count + 1,
    H2 = [pokeball|New], 
    ganti(T,Count2,Idx,New,T2),!.

ganti([H|T],Count,Idx,New,[H2|T2]):-
    Idx =\= Count, Count2 is Count + 1,H2 = H,
    ganti(T,Count2,Idx,New,T2),!.

updatepokemon(DataPoke,Idx):-
    inv(L),
    ganti(L,1,Idx,DataPoke,L2),
    retract(inv(L)),
    assertz(inv(L2)).

makeParty(Idxpok1,Idxpok2,Idxpok3,Idxpok4):-
    bukaTas(Idxpok1,[pokeball|Poke1]),
    bukaTas(Idxpok2,[pokeball|Poke2]),
    bukaTas(Idxpok3,[pokeball|Poke3]),
    bukaTas(Idxpok4,[pokeball|Poke4]),
    assertz(party(1,Poke1,Idxpok1)),
    assertz(party(2,Poke2,Idxpok2)),
    assertz(party(3,Poke3,Idxpok3)),
    assertz(party(4,Poke4,Idxpok4)).

buangParty:-
    party(1,Poke1,Idx1),
    party(2,Poke2,Idx2),
    party(3,Poke3,Idx3),
    party(4,Poke4,Idx4),
    updatepokemon(Poke1,Idx1),
    updatepokemon(Poke2,Idx2),
    updatepokemon(Poke3,Idx3),
    updatepokemon(Poke4,Idx4),
    retract(party(1,Poke1,Idx1)),
    retract(party(2,Poke2,Idx2)),
    retract(party(3,Poke3,Idx3)),
    retract(party(4,Poke4,Idx4)).
    
    

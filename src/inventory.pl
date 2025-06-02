:-dynamic(inv/1). 
:-dynamic(party/3).
:- dynamic(activePokemon/5).
:- include('facts.pl').

% inv([[pokeball,raichu,100],[pokeball,charmander,0,12,15,15,100],[pokeball,squirtle,40,12,15,15,1],[pokeball,pidgey,40,12,15,15,2],[pokeball,charmeleon,40,12,15,15,10000]]).
% party(1, [charmander,0,12,15,15],2).
% party(2, [squirtle,0,12,15,15],3).
% party(3, [pidgey,0,12,15,15],4).
% party(4, [charmeleon,0,12,15,15],5).

append([],X,X).
append([X|Y],Z,[X|W]) :- append(Y,Z,W). 
remove([],Count,X,[]):-!.
remove([X|Y],Z,Z,L) :- 
    Z1 is Z + 1, remove(Y,Z1,Z,L), !.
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
    inv(L), count(L,0,X).

indexOf([Element|_], Element, 1):- !.
indexOf([_|Tail], Element, Index):-
  indexOf(Tail, Element, Index1),
  !,
  Index is Index1+1.

insertPokemon(X):-
    inv(L),
    indexOf(L, [pokeball,-|T], Idx),
    updatepokemon(X,Idx).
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
heal_all([[pokeball,Name, HP, ATK, DEF, Level,_] | Rest], Mode, [[pokeball,Name, NewHP, ATK, DEF, Level,_]| RestHealed]) :-
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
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


printTas:-
    inv(List),
    longest_atom_length(List, MaxLen),
    ColWidth is max(MaxLen, 4) + 2,
    print_table_header(ColWidth),
    print_rows_with_index(List, 1, ColWidth),
    print_table_border(ColWidth).

% Calculate length of the longest atom in the list
longest_atom_length([], 0).
longest_atom_length([[pokeball,H|T1]|T], MaxLen) :-
    atom_length(H, Len),
    longest_atom_length(T, TempMax),
    MaxLen is max(Len, TempMax),!.

longest_atom_length([H|T], MaxLen) :-
    atom_length(H, Len),
    longest_atom_length(T, TempMax),
    MaxLen is max(Len, TempMax),!.

% Print table header
print_table_header(ColWidth) :-
    print_table_border(ColWidth),
    write('| Index | '),
    write_padded('Item', ColWidth),
    write('|'), nl,
    print_table_border(ColWidth).

% Print table border
print_table_border(ColWidth) :-
    write('+-------+'),
    write_dashes(ColWidth),
    write('+'), nl.

% Print each row with index
print_rows_with_index([], _, _).
print_rows_with_index([H|T], Index, ColWidth) :-
    write('|   '), write(Index), write('   | '),
    write_padded(H, ColWidth),
    write('|'), nl,
    NextIndex is Index + 1,
    print_rows_with_index(T, NextIndex, ColWidth).

% Write dashes for border
write_dashes(0).
write_dashes(N) :-
    write('-'),
    N1 is N - 1,
    write_dashes(N1).

% Pad atom to fit column width
write_padded([pokeball,-|T], Width) :-
    atom_length(pokeball, Len),
    write(pokeball),
    Spaces is Width - Len,
    write_spaces(Spaces),!.
write_padded([pokeball,H|T], Width) :-
    atom_length(H, Len),
    write(H),
    Spaces is Width - Len,
    write_spaces(Spaces),!.
write_padded(Atom, Width) :-
    atom_length(Atom, Len),
    write(Atom),
    Spaces is Width - Len,
    write_spaces(Spaces),!.

% Write N spaces
write_spaces(0).
write_spaces(N) :-
    N > 0,
    write(' '),
    N1 is N - 1,
    write_spaces(N1).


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
    bukaTas(Idxpok1,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    bukaTas(Idxpok2,[pokeball,Name2, HP2, ATK2, DEF2, Level2,Exp2]),
    bukaTas(Idxpok3,[pokeball,Name3, HP3, ATK3, DEF3, Level3,Exp3]),
    bukaTas(Idxpok4,[pokeball,Name4, HP4, ATK4, DEF4, Level4,Exp4]),
    assertz(party(1,[Name, HP, ATK, DEF, Level],Idxpok1)),
    assertz(party(2,[Name2, HP2, ATK2, DEF2, Level2],Idxpok2)),
    assertz(party(3,[Name3, HP3, ATK3, DEF3, Level3],Idxpok3)),
    assertz(party(4,[Name4, HP4, ATK4, DEF4, Level4],Idxpok4)).


evolve([Name, HP, ATK, DEF, Level,Exp],[EvolTo, NewHP, NewATK, NewDEF, 0,Exp]):-
    pokemon(Name, _, _, _, _, _, _, EvolLevel, EvolTo, _, _),
    pokemon(EvolTo, _, _, NewLevel, NewHP, NewATK, NewDEF, _, _, _, _),
    EvolLevel > 0,
    Level >= EvolLevel,
    write(Name), write(' has evolved into '), write(EvolTo), write('!'), nl,!.
naikLevel([Name, HP, ATK, DEF, Level],Exp,[Name, NewHP, NewATK, NewDEF, NewLevel,NewExp]):-
    pokemon(Name, Rarity, _, _, _, _, _, EvolLevel, EvolTo, _, _),
    exp_naik(Rarity, Level, ExpNeeded),exp_diberikan(Rarity, Level, ExpPlus),
    Exp + ExpPlus < ExpNeeded,
    NewLevel is Level,
    NewHP is HP,
    NewATK is ATK,
    NewDEF is DEF,
    NewExp is Exp + ExpPlus,!.
naikLevel([Name, HP, ATK, DEF, Level],Exp,[NewName, NewHP, NewATK, NewDEF, NewLevel2,NewExp]):-
    pokemon(Name, Rarity, _, _, _, _, _, _, _, _, _),
    exp_naik(Rarity, Level, ExpNeeded),exp_diberikan(Rarity, Level, ExpPlus),
    Exp + ExpPlus >= ExpNeeded,
    NewLevel is Level + 1,
    NewExp is Exp + ExpPlus - ExpNeeded,
    evolve([Name, HP, ATK, DEF, NewLevel,NewExp],[NewName, NewHP, NewATK, NewDEF, NewLevel2,NewExp]),!.
    
naikLevel([Name, HP, ATK, DEF, Level],Exp,[Name, NewHP, NewATK, NewDEF, NewLevel,NewExp]):-
    % pokemon(Nama, Rarity, Tipe, LevelAwal, HP, Attack, Defence, EvolusiLevel, Evolusike, Skill1, Skill2).
    pokemon(Name, Rarity, Type, _, HP1, _, _, _, _, _, _),
    exp_naik(Rarity, Level, ExpNeeded),exp_diberikan(Rarity, Level, ExpPlus),
    Exp + ExpPlus >= ExpNeeded,
    NewLevel is Level + 1,
    \+ evolve([Name, HP, ATK, DEF, NewLevel],[_,_,_,_,_,_]),
    write(Name), write(' leveled up to level '), write(NewLevel), write('!'), nl,
    NewHP is HP1 + (2 * (Level - 1)),
    NewATK is ATK + 1,
    NewDEF is DEF + 1,
    NewExp is Exp + ExpPlus - ExpNeeded,!.

buangParty(Win):-
    Win is 0,
    party(1,[Name, HP, ATK, DEF, Level],Idx1),
    party(2,[Name2, HP2, ATK2, DEF2, Level2],Idx2),
    party(3,[Name3, HP3, ATK3, DEF3, Level3],Idx3),
    party(4,[Name4, HP4, ATK4, DEF4, Level4],Idx4),
    bukaTas(Idx1,[pokeball,_, _, _, _, _,Exp]),
    bukaTas(Idx2,[pokeball,_, _, _, _, _,Exp2]),
    bukaTas(Idx3,[pokeball,_, _, _, _, _,Exp3]),
    bukaTas(Idx4,[pokeball,_, _, _, _, _,Exp4]),
    updatepokemon([Name, HP, ATK, DEF, Level,Exp],Idx1),
    updatepokemon([Name2, HP2, ATK2, DEF2, Level2,Exp2],Idx2),
    updatepokemon([Name3, HP3, ATK3, DEF3, Level3,Exp3],Idx3),
    updatepokemon([Name4, HP4, ATK4, DEF4, Level4,Exp4],Idx4),
    retract(party(1,Poke1,Idx1)),
    retract(party(2,Poke2,Idx2)),
    retract(party(3,Poke3,Idx3)),
    retract(party(4,Poke4,Idx4)),!.
buangParty(Win):-
    Win is 1,
    party(1,Poke1,Idx1),
    party(2,Poke2,Idx2),
    party(3,Poke3,Idx3),
    party(4,Poke4,Idx4),
    bukaTas(Idx1,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    bukaTas(Idx2,[pokeball,Name2, HP2, ATK2, DEF2, Level2,Exp2]),
    bukaTas(Idx3,[pokeball,Name3, HP3, ATK3, DEF3, Level3,Exp3]),
    bukaTas(Idx4,[pokeball,Name4, HP4, ATK4, DEF4, Level4,Exp4]),
    NewExp is Exp,
    NewExp2 is Exp2, 
    NewExp3 is Exp3,
    NewExp4 is Exp4,
    naikLevel(Poke1,NewExp,NewPoke1),
    naikLevel(Poke2,NewExp2,NewPoke2),
    naikLevel(Poke3,NewExp3,NewPoke3),
    naikLevel(Poke4,NewExp4,NewPoke4),
    updatepokemon(NewPoke1,Idx1),
    updatepokemon(NewPoke2,Idx2),
    updatepokemon(NewPoke3,Idx3),
    updatepokemon(NewPoke4,Idx4),
    retract(party(1,Poke1,Idx1)),
    retract(party(2,Poke2,Idx2)),
    retract(party(3,Poke3,Idx3)),
    retract(party(4,Poke4,Idx4)),!.
    

switchParty(Idx,Success):-
    party(Idx,[Name2, HP2, ATK2, DEF2, Level2],IdxParty),
    HP2 =< 0, Success is 0,!.
switchParty(Idx2,Success):-
    party(Idx2,[Name2, HP2, ATK2, DEF2, Level2],IdxParty),
    \+activePokemon(Name, HP, ATK, DEF, Level),
    assertz(activePokemon(Name2, HP2, ATK2, DEF2, Level2)),
    
    Success is 1,!.
switchParty(Idx2,Success):-
    party(Idx2,[Name2, HP2, ATK2, DEF2, Level2],IdxParty),
    activePokemon(Name, HP, ATK, DEF, Level),
    retract(party(Idx,[Name, X, ATK, DEF, Level],IdxParty2)),
    assertz(party(Idx,[Name, HP, ATK, DEF, Level],IdxParty2)),
    retract(activePokemon(Name, HP, ATK, DEF, Level)),
    assertz(activePokemon(Name2, HP2, ATK2, DEF2, Level2)),
    
    Success is 1,!.
item(X,Y):-
    X is 1,
    Y = 'Hyper Potion',!.
item(X,Y):-
    X > 1, X=<4,
    Y = 'Super Potion',!.
item(X,Y):-
    X > 1, X>4, X=<10,
    Y = 'potion',!.
item(X,Y):-
    X > 1, X>4, X>10,X=<20,
    Y = [pokeball,-, -,-,-,-],!.
itemDrop:-
    random(1, 20, Rand),
    item(Rand, Item),
    insert(Item).
useItem(Idx):-
    bukaTas(Idx,'potion'),
    activePokemon(Poke, HP, ATK, DEF, Level),
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    TempHP is HP + round(0.2 * MaxHP),
    NewHP is min(TempHP, MaxHP),
    retract(activePokemon(Poke, HP, ATK, DEF, Level)),
    assertz(activePokemon(Poke, NewHP, ATK, DEF, Level)),
    del(Idx),!.
useItem(Idx):-
    bukaTas(Idx,'Super Potion'),
    activePokemon(Poke, HP, ATK, DEF, Level),
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    TempHP is HP + round(0.5 * MaxHP),
    NewHP is min(TempHP, MaxHP),
    retract(activePokemon(Poke, HP, ATK, DEF, Level)),
    assertz(activePokemon(Poke, NewHP, ATK, DEF, Level)),
    del(Idx),!.
useItem(Idx):-
    bukaTas(Idx,'Hyper Potion'),
    activePokemon(Poke, HP, ATK, DEF, Level),
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    NewHP is  MaxHP,
    retract(activePokemon(Poke, HP, ATK, DEF, Level)),
    assertz(activePokemon(Poke, NewHP, ATK, DEF, Level)),
    del(Idx),!.
useItem(Idx):-
    bukaTas(Idx,Nope),
    write('You can\'t use that item!'),  nl, !.

        
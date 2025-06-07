:-dynamic(inv/1). 
:-dynamic(party/3).
:- dynamic(activePokemon/5).
:- include('facts.pl').

% inv([[pokeball,raichu,100],[pokeball,charmander,0,12,15,15,1000],[pokeball,squirtle,40,12,15,15,1],[pokeball,pidgey,40,12,15,15,2],[pokeball,charmeleon,40,12,15,15,10000]]).
% party(1, [charmander,0,12,15,15],2).
% party(2, [squirtle,0,12,15,15],3).
% party(3, [pidgey,0,12,15,15],4).
% party(4, [pidgey,0,12,15,15],4).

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

heal_party_partial :-
    forall(party(Slot, _, Idx), (
        bukaTas(Idx, [pokeball, Name, HP, ATK, DEF, Level, _]),
        hp(Name, BaseHP),
        MaxHP is BaseHP + (2 * (Level - 1)),
        TempHP is HP + round(0.2 * MaxHP),
        NewHP is min(TempHP, MaxHP),
        retract(party(Slot, _, Idx)),
        assertz(party(Slot, [Name, NewHP, ATK, DEF, Level], Idx))
    )), nl.

heal_party :-
    forall(party(Slot, _, Idx), (
        bukaTas(Idx, [pokeball, Name, HP, ATK, DEF, Level, _]),
        hp(Name, BaseHP),
        MaxHP is BaseHP + (2 * (Level - 1)),
        retract(party(Slot, _, Idx)),
        assertz(party(Slot, [Name, MaxHP, ATK, DEF, Level], Idx))
    )), nl.

heal_partial :-
    inv(L),
    player_pos(X, Y),
    heal_all(L, partial, LHealed, 0),
    heal_party_partial,
    retract(inv(L)),
    assertz(inv(LHealed)),
    write('All Pokemon healed by 20% of their max HP.'), nl.

heal:-
    inv(L),
    player_pos(X, Y),
    curr_tile(Tile),
    pokeheal(Healamount),
    ( 
        Tile = ' H ' ->
            Mode = full,
            heal_party
        ;   
            write('You can\'t heal outside the PokeCenter!'),
            fail
    ),
    heal_all(L, Mode, LHealed, Healamount),
    NewHealAmount is Healamount + 1,
    retract(pokeheal(_)),
    assertz(pokeheal(NewHealAmount)),
    retract(inv(L)),
    assertz(inv(LHealed)),
    (
        NewHealAmount < 3 ->
            write('All Pokemon healed to max HP at PokeCenter!'), nl
        ; 
            true
    ).

heal_all(_, _, _, X):-
    X > 1,
    write('You\'ve used up all your heal in pokecenter!'), nl, !.
heal_all([], _, [], _).
heal_all([[pokeball,-, HP, ATK, DEF, Level,Exp] | Rest], Mode, [[pokeball,-, NewHP, ATK, DEF, Level,Exp]| RestHealed], X) :-
    heal_all(Rest, Mode, RestHealed, X).
heal_all([[pokeball,Name, HP, ATK, DEF, Level,Exp] | Rest], Mode, [[pokeball,Name, NewHP, ATK, DEF, Level,Exp]| RestHealed], X) :-
    hp(Name, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    ( 
        Mode = full ->
            NewHP = MaxHP
        ; Mode = partial ->
            TempHP is HP + round(0.2 * MaxHP),
            NewHP is min(TempHP, MaxHP)
    ),
    heal_all(Rest, Mode, RestHealed, X).
heal_all([Other | Rest], Mode, [Other | RestHealed], X) :- 
    heal_all(Rest, Mode, RestHealed, X).


elmt([H|T],Count,Idx,Res):-
    Idx =:= Count,
    Res = H.
elmt([H|T],Count,Idx,Res):-
    Idx =\= Count, Count2 is Count + 1,
    elmt(T,Count2,Idx,Res).
bukaTas(Idx,Res):-
    Count is 1, inv(L),
    elmt(L,Count,Idx,Res).


printTas:-
    inv(List),
    longest_atom_length(List, MaxLen),
    ColWidth is max(MaxLen, 4) + 2,
    print_table_header(ColWidth),
    print_rows_with_index(List, 1, ColWidth),
    print_table_border(ColWidth).

longest_atom_length([], 0).
longest_atom_length([[pokeball,H|T1]|T], MaxLen) :-
    atom_length(H, Len),
    longest_atom_length(T, TempMax),
    MaxLen is max(Len, TempMax),!.

longest_atom_length([H|T], MaxLen) :-
    atom_length(H, Len),
    longest_atom_length(T, TempMax),
    MaxLen is max(Len, TempMax),!.

print_table_header(ColWidth) :-
    print_table_border(ColWidth),
    write('| Index |'),
    write_padded('Item', ColWidth),
    write('| Level |'), nl,
    print_table_border(ColWidth).

print_table_border(ColWidth) :-
    write('+-------+'),
    write_dashes(ColWidth),
    write('+-------+'), nl.

print_rows_with_index([], _, _).
print_rows_with_index([H|T], Index, ColWidth) :-
    Index < 10, 
    write('|   '), write(Index), write('   | '),
    get_level_from_item(H, Level),
    write_padded(H, ColWidth),
    format('|  ~w   |~n', [Level]),
    NextIndex is Index + 1,
    print_rows_with_index(T, NextIndex, ColWidth),!.
print_rows_with_index([H|T], Index, ColWidth) :-
    Index >= 10, 
    write('|  '), write(Index), write('   | '),
    get_level_from_item(H, Level),
    write_padded(H, ColWidth),
    format('|  ~w   |~n', [Level]),
    NextIndex is Index + 1,
    print_rows_with_index(T, NextIndex, ColWidth).

get_level_from_item([pokeball, _, _, _, _, Level, _], Level) :- !.
get_level_from_item(_, '-') :- !.  

write_dashes(0).
write_dashes(N) :-
    write('-'),
    N1 is N - 1,
    write_dashes(N1).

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
makeParty([],Count):-!.
makeParty([H|T],Count):-
    bukaTas(H,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    assertz(party(Count,[Name, HP, ATK, DEF, Level],H)),
    Count1 is Count + 1,
    makeParty(T,Count1),!.
    % bukaTas(Idxpok2,[pokeball,Name2, HP2, ATK2, DEF2, Level2,Exp2]),
    % bukaTas(Idxpok3,[pokeball,Name3, HP3, ATK3, DEF3, Level3,Exp3]),
    % bukaTas(Idxpok4,[pokeball,Name4, HP4, ATK4, DEF4, Level4,Exp4]),
    % assertz(party(2,[Name2, HP2, ATK2, DEF2, Level2],Idxpok2)),
    % assertz(party(3,[Name3, HP3, ATK3, DEF3, Level3],Idxpok3)),
    % assertz(party(4,[Name4, HP4, ATK4, DEF4, Level4],Idxpok4)).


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
updateAfterBattle(Win,Count):-
    Win is 0,
    \+party(Count,[Name, HP, ATK, DEF, Level],Idx1),!.
updateAfterBattle(Win,Count):-
    Win is 0,
    party(Count,[Name, HP, ATK, DEF, Level],Idx1),
    bukaTas(Idx1,[pokeball,_, _, _, _, _,Exp]),
    updatepokemon([Name, HP, ATK, DEF, Level,Exp],Idx1),
    Count1 is Count + 1,
    updateAfterBattle(Win,Count1),!.
updateAfterBattle(Win,Count):-
    Win is 1,
    \+party(Count,[Name, HP, ATK, DEF, Level],Idx1),!.
updateAfterBattle(Win,Count):-
    Win is 1,
    party(Count,Poke1,Idx1),
    bukaTas(Idx1,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    NewExp is Exp,
    naikLevel(Poke1,NewExp,[NewName, NewHP, NewATK, NewDEF, NewLevel,NewExp2]),
    updatepokemon([NewName, NewHP, NewATK, NewDEF, NewLevel,NewExp2],Idx1),
    retract(party(Count,_,Idx1)),
    assertz(party(Count,[NewName, NewHP, NewATK, NewDEF, NewLevel],Idx1)),
    Count1 is Count + 1,
    updateAfterBattle(Win,Count1),!.
    
switchParty(Idx,Success):-
    cekHidup(1,Continue), Continue is 0,Success is 2,!.
switchParty(Idx,Success):-
    party(Idx,[Name2, HP2, ATK2, DEF2, Level2],IdxParty),
    HP2 =< 0,
    write('Fail! '), write(Name2), write(' is down!'), nl, nl,
    Success is 0,!.
switchParty(Idx2,Success):-
    party(Idx2,[Name2, HP2, ATK2, DEF2, Level2],IdxParty),
    \+activePokemon(Name, HP, ATK, DEF, Level), 
    assertz(activeIndex(Idx2)),
    assertz(activePokemon(Name2, HP2, ATK2, DEF2, Level2)),

    write(Name2), write('! i choose you'),write('!'), nl,
    
    Success is 1,!.
switchParty(Idx2,Success):-
    party(Idx2,[Name2, HP2, ATK2, DEF2, Level2],IdxParty),
    activePokemon(Name, HP, ATK, DEF, Level),
    retract(activeIndex(_)),
    assertz(activeIndex(Idx2)),
    retract(party(Idx,[Name, X, _, _, _],IdxParty2)),
    assertz(party(Idx,[Name, HP, ATK, DEF, Level],IdxParty2)),
    retract(activePokemon(Name, HP, ATK, DEF, Level)),
    assertz(activePokemon(Name2, HP2, ATK2, DEF2, Level2)),
    write(Name2), write('! i choose you'),write('!'), nl,
    Success is 1,!.
item(X,Y,Z):-
    X is 1,
    Y = 'Hyper Potion',
    Z = 'Hyper Potion', !.
item(X,Y,Z):-
    X > 1, X=<4,
    Y = 'Super Potion', 
    Z = 'Super Potion', !.
item(X,Y,Z):-
    X > 1, X>4, X=<10,
    Y = 'Potion', 
    Z = 'Potion', !.
item(X,Y,Z):-
    X > 1, X>4, X>10,X=<20,
    Y = [pokeball,-, -,-,-,-],
    Z = 'Pokeball', !.
itemDrop:-
    random(1, 20, Rand),
    item(Rand, Item, ItemName),
    ( active_quest(_, 1) -> update_quest(1) ; true ),
    write('You Acquired a '), write(ItemName), write('!!'), nl,
    insert(Item).
useItem(Idx):-
    bukaTas(Idx,'Potion'),
    activePokemon(Poke, HP, ATK, DEF, Level),
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    TempHP is HP + round(0.2 * MaxHP),
    NewHP is min(TempHP, MaxHP),
    retract(activePokemon(Poke, HP, ATK, DEF, Level)),
    assertz(activePokemon(Poke, NewHP, ATK, DEF, Level)),
    del(Idx),write('Succesfully healed '),write(Poke),write('!'),!.
useItem(Idx):-
    bukaTas(Idx,'Super Potion'),
    activePokemon(Poke, HP, ATK, DEF, Level),
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    TempHP is HP + round(0.5 * MaxHP),
    NewHP is min(TempHP, MaxHP),
    retract(activePokemon(Poke, HP, ATK, DEF, Level)),
    assertz(activePokemon(Poke, NewHP, ATK, DEF, Level)),
    del(Idx),write('Succesfully healed '),write(Poke),write('!'),!.
useItem(Idx):-
    bukaTas(Idx,'Hyper Potion'),
    activePokemon(Poke, HP, ATK, DEF, Level),
    hp(Poke, HPin),
    MaxHP is HPin + (2 * (Level - 1)),
    NewHP is  MaxHP,
    retract(activePokemon(Poke, HP, ATK, DEF, Level)),
    assertz(activePokemon(Poke, NewHP, ATK, DEF, Level)),
    del(Idx),
    write('Succesfully healed '),write(Poke),write('!'),!.
useItem(Idx):-
    bukaTas(Idx,Nope),
    write('You can\'t use that item!'), nl,write('You skipped a turn'), nl, !.
cekHidup(1,Continue):-
    \+party(1,[_, HP, _, _, _],_),Continue is 1,!.
cekHidup(Count,Continue):-
    party(Count,[_, HP, _, _, _],_),
    HP > 0,Continue is 1,!. 
cekHidup(Count,Continue):-
    \+party(Count,[_, _, _, _, _],_),Continue is 0,!.
cekHidup(Count,Continue):-
    party(Count,[_, HP, _, _, _],_),
    HP =< 0,Count1 is Count + 1,
    cekHidup(Count1,Continue),!.

setparty:-
    showbag,
    write('Set pokemon as you party member'), nl,
    write('Type setParty(<Party Index>, <Bag Index>)'), nl.

setParty(Idxpoke,Idxtas):-
    \+party(Idxpoke,X,Z),
    bukaTas(Idxtas,[pokeball,-, _, _, _, _,_]),write('This pokeball is empty!'), nl, !,
    infoParty.
setParty(Idxpoke,Idxtas):-
    party(Idxpoke,X,Z),
    bukaTas(Idxtas,[pokeball,-, _, _, _, _,_]),write('This pokeball is empty!'), nl, !,
    infoParty.
setParty(1,Idxtas):-
    \+party(1,_,_),
    bukaTas(Idxtas,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    assertz(party(1,[Name, HP, ATK, DEF, Level],Idxtas)),!,
    infoParty.
setParty(1,Idxtas):-
    party(1,_,_),
    bukaTas(Idxtas,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    retract(party(1,_,_)),
    assertz(party(1,[Name, HP, ATK, DEF, Level],Idxtas)),!,
    infoParty.
setParty(Idxpoke,Idxtas):-
    Idxpoke1 is Idxpoke - 1,
    \+party(Idxpoke1,_,_),write('Set your party from 1-4 sequentially, '), write(Idxpoke1),write(' can\'t be empty'), nl, !, 
    infoParty.
setParty(Idxpoke,Idxtas):-
    party(_,_,Idxtas),
    write('This pokemon is already being used in party'), nl, !,
    infoParty.
setParty(Idxpoke,Idxtas):-
    \+party(Idxpoke,_,_),
    bukaTas(Idxtas,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    assertz(party(Idxpoke,[Name, HP, ATK, DEF, Level],Idxtas)),!,
    infoParty.
setParty(Idxpoke,Idxtas):-
    party(Idxpoke,_,_),
    bukaTas(Idxtas,[pokeball,Name, HP, ATK, DEF, Level,Exp]),
    retract(party(Idxpoke,_,_)),
    assertz(party(Idxpoke,[Name, HP, ATK, DEF, Level],Idxtas)),!,
    infoParty.
infoparty:-
    infoParty.
infoParty:-
    write('Your current party: '), nl, 
    printParty(1),!.
item:-
    showbag,
    write('You can only use potion, super potion, and hyper potion'), nl,
    write('Choose an item to use (index): '),
    read(Idx),
    useItem(Idx), !.
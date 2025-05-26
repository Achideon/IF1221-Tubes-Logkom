:- include('facts.pl')
:- include('inventory.pl')

:- dynamic(effect/2).
:- dynamic(def_status/2).

% pokemon(Nama, Rarity, Tipe, LevelAwal, HP, Attack, Defence, EvolusiLevel, Evolusike, Skill1, Skill2).
% =================================================================
pokemon(charmander, common, fire, 5, 35, 15, 10, 15, charmeleon, scratch, ember).
pokemon(squirtle, common, water, 5, 40, 12, 15, 15, wartortle, tackle, water_gun).
pokemon(pidgey, common, flying, 5, 30, 14, 10, 0, none, tackle, gust).
pokemon(charmeleon, common, fire, 16, 45, 16, 11, 0, none, ember, fire_spin).
pokemon(wartortle, common, water, 16, 50, 13, 16, 0, none, water_gun, bubble).
pokemon(pikachu, rare, electric, 5, 30, 16, 10, 0, none, thunder_shock, quick_attack).
pokemon(geodude, rare, rock, 5, 30, 20, 25, 0, none, tackle, rock_throw).
pokemon(snorlax, epic, normal, 5, 70, 30, 20, 0, none, tackle, rest).
pokemon(articuno, legendary, ice, 5, 60, 28, 35, 0, none, gust, ice_shard).
pokemon(mewtwo, legendary, psychic, 20, 250, 300, 250, 0, none, psychic_blast, mind_shock).


% skill(NamaSkill, Tipe, Power, Efek)
% =================================================================
skill(tackle, normal, 35, none).
skill(scratch, normal, 35, none).
skill(ember, fire, 40, burn).
skill(water_gun, water, 40, none).
skill(gust, flying, 30, none).
skill(fire_spin, fire, 35, burn2).
skill(bubble, water, 30, atk_down).
skill(thunder_shock, electric, 40, paralyze).
skill(quick_attack, normal, 30, first).
skill(rock_throw, rock, 50, none).
skill(rest, normal, 0, heal_sleep).
skill(ice_shard, ice, 40, first). 
skill(psychic_blast, psychic, 200, confuse).
skill(mind_shock, psychic, 300, aoe).

% efektif(SkillType, TargetType, Modifier).
% =================================================================
efektif(fire, ice, 1.5).
efektif(fire, water, 0.5).
efektif(fire, rock, 0.5).
efektif(fire, fire, 0.5).
efektif(water, fire, 1.5).
efektif(water, rock, 1.5).
efektif(water, electric, 0.5).
efektif(water, water, 0.5).
efektif(electric, water, 1.5).
efektif(electric, flying, 1.5).
efektif(electric, electric, 0.5).
efektif(electric, rock, 0.5).
efektif(flying, electric, 0.5).
efektif(flying, rock, 0.5).
efektif(flying, ice, 0.5).
efektif(rock, fire, 1.5).
efektif(rock, flying, 1.5).
efektif(rock, ice, 1.5).
efektif(rock, water, 0.5).
efektif(rock, rock, 0.5).
efektif(ice, flying, 1.5).
efektif(ice, fire, 0.5).
efektif(ice, rock, 0.5).
efektif(ice, water, 0.5).
efektif(ice, ice, 0.5).
efektif(normal, rock, 0.5).


startbattle:-
    pokemon(Ourpokemon, _, _, _, HP1, _, _, _, _, _, _),
    pokemon(EnemyMon, _, _, _, HP2, _, _, _, _, _, _),
    assertz(battle_hp(Ourpokemon, HP1)),
    assertz(battle_hp(EnemyMon, HP2)),
    assertz(battle_status(Ourpokemon, true)),
    write('SENTOKASIHIIIIIIII!!!!!!!!!'), nl, nl,
    write('Your Pokemon : '), write(Ourpokemon), nl,
    write('Enemy : '), write(EnemyMon), nl.


endbattle :- 
    battle_state(P1, P2),
    battle_hp(P1, HP1),
    battle_hp(P2, HP2),
    ( HP1 =< 0, HP2 =< 0 -> write('Draw!')
    ; HP1 =< 0 -> write(P2), write(' won the match!')
    ; HP2 =< 0 -> write(P1), write(' won the match!')), nl,
    retractall(battle_state(_, _)),
    retractall(battle_hp(_,_)),
    retractall(battle_status(_,_)).


% Damage = (PowerSkil * ATKPenyerang / DEFBertahan * ⅕ ) * ModifierTipe

damage(PowerSkil, AtkX, DefY, ModifierTipe, Dmg):-
    Dmg is PowerSkil * ModifierTipe * AtkX / (DefY / 5).

enemyturn(X, Y, Act):-
    Act = 1.

enemyturn(X, Y, Act):-
    Act = 2.

enemyturn(X, Y, Act):-
    Act = 3.

attack:-
    battle_state(X, Y),
    poke_attack(X, Y).

defend:-
    battle_state(X, Y),
    poke_defend(X, Y).

skill(Num):-
    battle_state(X, Y),
    poke_skill(X, Y, Num).

poke_attack(X, Y):-
    % Pikachu menyerang Bulbasaur!
    write(X), write(' menyerang '), write(Y), write('!'), nl,
    % pokemon(Nama, Rarity, Tipe, LevelAwal, HP, Attack, Defence, EvolusiLevel, Evolusike).
    pokemon(X,_,TipeX,LaX,HPX,AtkX,DefX,_,_,S1X,S2X),
    pokemon(Y,_,TipeY,LaY,HPY,AtkY,DefY,_,_,S1Y,S2Y),
    efektif(TipeX,TipeY,ModifierTipe),
    damage(1, AtkX, DefY, ModifierTipe, Dmg),
    battle_hp(Y, CurHPY),
    NextHPY is CurHPY - Dmg,
    write('HP '), write(Y), write(' tersisa '), write(NextHPY), write('/'), write(HPY), nl,
    retract(battle_hp(Y, CurHPY)),
    assertz(battle_hp(Y, NextHPY)),
    random(1, 3, Act),
    write('(Giliran monster lawan.)'), nl,
    enemyturn(X, Y, Act).

poke_defend(X, Y):-
    pokemon(X,_,TipeX,LaX,HPX,AtkX,DefX,_,_,S1X, S2X),
    pokemon(Y,_,TipeY,LaY,HPY,AtkY,DefY,_,_,S1Y, S2Y),
    DefX is DefX * 13 / 10,
    write(X), write(' dalam posisi bertahan! Defense naik 30% untuk 1 turn.'), nl
    enemyturn(X, Y, Act).

poke_skill(X, Y, Num):-

    enemyturn(X, Y, Act).

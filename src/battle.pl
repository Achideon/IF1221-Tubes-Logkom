:- include('facts.pl').
:- include('inventory.pl').

:- dynamic(effect/2).
:- dynamic(def_status/1).

:- dynamic(activePokemon/5).
:- dynamic(activeIndex/1).
:- dynamic(enemyPokemon/5).
:- dynamic(maxEnemyHP/1).
:- dynamic(maxHP/2).
:- dynamic(atklost/2).
:- dynamic(dot/2).
:- dynamic(stunChance/1).
% activePokemon(Name, HP, ATK, DEF, Level)
party(1, [wartortle,40,12,15,15]).
enemyPokemon(charmander,35,15,10,5).
activeIndex(1).
maxHP(1, 40).
% enemyPokemon(Name, HP, ATK, DEF, Level)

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
skillPokemon(tackle, normal, 35, none).
skillPokemon(scratch, normal, 35, none).
skillPokemon(ember, fire, 40, burn).
skillPokemon(water_gun, water, 40, none).
skillPokemon(gust, flying, 30, none).
skillPokemon(fire_spin, fire, 35, burn2).
skillPokemon(bubble, water, 30, atk_down).
skillPokemon(thunder_shock, electric, 40, paralyze).
skillPokemon(quick_attack, normal, 30, none).
skillPokemon(rock_throw, rock, 50, none).
skillPokemon(rest, normal, 0, heal_sleep).
skillPokemon(ice_shard, ice, 40, none). 
skillPokemon(psychic_blast, psychic, 200, confuse).
skillPokemon(mind_shock, psychic, 300, aoe).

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
efektif(normal, rock, 0).


startbattle:-
    party(1, [NameX, HPX, AtkX, DefX, LevelX]),
    assertz(activePokemon(NameX, HPX, AtkX, DefX, LevelX)),
    enemyPokemon(NameY,HPY,_,_,_),
    assertz(maxEnemyHP(HPY)),
    write('SENTOKASIHIIIIIIII!!!!!!!!!'), nl, nl,
    write('Your Pokemon : '), write(NameX), nl,
    write('Enemy : '), write(NameY), nl,

    % set everything to 0
    assertz(def_status(0)),
    assertz(atklost(0, 0)),
    assertz(atklost(1, 0)),
    assertz(stunChance(0)).

% endbattle :- 
%     battle_state(P1, P2),
%     battle_hp(P1, HP1),
%     battle_hp(P2, HP2),
%     ( HP1 =< 0, HP2 =< 0 -> write('Draw!')
%     ; HP1 =< 0 -> write(P2), write(' won the match!')
%     ; HP2 =< 0 -> write(P1), write(' won the match!')), nl,
%     retractall(battle_state(_, _)),
%     retractall(battle_hp(_,_)),
%     retractall(battle_status(_,_)).


% Damage = (PowerSkil * ATKPenyerang / DEFBertahan * 1/5 ) * ModifierTipe

damage(SPow, AtkX, DefY, ModifierTipe, Return):-
    Return is SPow * ModifierTipe * AtkX / (DefY * 5).

normalizeDef(Def, NormalDef):-    
    def_status(DefMov),
    (
        DefMov == 1 ->
            NormalDef is Def * 10 / 13,
            retract(def_status(_)),
            assertz(def_status(0))
        ; 
            NormalDef is Def
    ).

nameTypeEff(NameX, NameY, Return):-
    pokemon(NameX,_,TipeX,_,_,_,_,_,_,_,_),
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(TipeX, TipeY, ModifierTipe) ->
            Return is ModifierTipe
        ;
            Return = 1
    ). % !!!! THIS MIGHT BE WRONG !!!!

attack:-
    poke_attack(1),
    random(1, 3, Act),
    enemyturn(Act).

defend:-
    poke_defend(1),
    random(1, 3, Act),
    enemyturn(Act).

skill(Num):-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    (
        Num == 1 ->
            poke_skill(1, S1), % 1 == skill dari player ke musuh
            random(1, 3, Act),
            enemyturn(Act)
        ; LevelX > 9, Num == 2 ->
            poke_skill(1, S2),
            random(1, 3, Act),
            enemyturn(Act)
        ; write('Skill is invalid! What are you trying to access :p')
    ).

skillcheck:-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    write('1. '), write(S1), nl,
    (
        LevelX > 9 ->
            write('2. '), write(S2), nl
        ; true
    ).

enemyturn(1):-
    poke_attack(0).

enemyturn(2):-
    poke_defend(0).

% PROSES ATTACK
% PLAYER = 1 JIKA PENYERANG ADALAH PEMAIN
% PLAYER = 0 JIKA PENYERANG ADALAH LAWAN
poke_attack(Player):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
            maxEnemyHP(MaxHPY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX),
            activeIndex(Idx),
            maxHP(Idx,MaxHPY)
    ),

    % Pikachu menyerang Bulbasaur!
    write(NameX), write(' menyerang '), write(NameY), write('!'), nl,
    
    nameTypeEff(NameX, NameY, ModifierTipe), % efektivitas tipe
    damage(1, AtkX, DefY, ModifierTipe, Dmg),
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY), nl,

    normalizeDef(DefY, NormalDefY),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,HPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,AtkY,NormalDefY,LevelY))
            nl, write('(Giliran monster lawan.)'), nl
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,HPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,AtkY,NormalDefY,LevelY)),
            write('(Giliran pemain.)'), nl
    ).

poke_defend(Player):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
        ; 
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX)
    ),
    retract(def_status(_)),
    assertz(def_status(1)),
    NewDefX is DefX * 13 / 10,
    write(NameX), write(' dalam posisi bertahan! Defense naik 30% untuk 1 turn.'), nl
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,HPX,AtkX,NewDefX,LevelX))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,HPX,AtkX,NewDefX,LevelX))
    ).

% DAFTAR SKILL
poke_skill(Player, SName):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX)
    ),
    skillPokemon(SName, SType, SPow, SEff),
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(SType, TipeY, ModifierTipe) ->
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
        ;
            ModifierTipe = 1,
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
    ), % !!!! THIS MIGHT BE WRONG !!!!
    NewHPY is HPY - Dmg,
    (
        % Checking for Effects
        SEff == burn ->
            assertz(dot(Player, 3, 2))
        ;
        SEff == burn2 ->
            assertz(dot(Player, 5, 2))
        ;
        SEff == atk_down ->
            atklost(Player, Counter),
            NewAtkY is AtkY - 3,
            NewCounter is Counter + 1,
            retract(atkLost(Player, Counter)),
            assertz(atkLost(Player, NewCounter))
        ;
        SEff == paralyze ->
            retract(stunChance(0)),
            assertz(stunChance(1))
        ;
        SEff == heal_sleep ->
            NewHPX is HPX * 140 / 100
    ),
    normalizeDef(DefY, NormalDefY),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,NewAtkY,NormalDefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,NewAtkY,NormalDefY,LevelY))
    ).
    
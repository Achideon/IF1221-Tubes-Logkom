:- include('facts.pl').
:- include('inventory.pl').
:- include('map.pl').

:- dynamic(effect/2).
:- dynamic(defStatus/2).
:- dynamic(endbattle_done/0).

:- dynamic(party/3).
:- dynamic(activePokemon/5).
:- dynamic(activeIndex/1).
:- dynamic(enemyPokemon/5).
:- dynamic(maxEnemyHP/1).
:- dynamic(maxHP/2).
:- dynamic(atklost/2).
:- dynamic(dot/3).
:- dynamic(stunChance/1).
% activePokemon(Name, HP, ATK, DEF, Level)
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
efektif(normal, rock, 0.5).

startbattle:-
    assertz(party(1, [charmander, 59,27,22,13], 1)), % PLACEHOLDER
    assertz(party(2, [wartortle, 70,27,30,16], 2)), % PLACEHOLDER
    assertz(party(3, [pikachu, 52,27,21,12], 3)), % PLACEHOLDER
    assertz(party(4, [snorlax, 90,40,30,11], 4)), % PLACEHOLDER
    party(1, [Name1, HP1,_,_,Level1], IdxTas1), pokemon(Name1,_,_,_,HPBase1,_,_,_,_,_,_), HPMax1 is HPBase1 + (2 * Level1) - 2,
    party(2, [Name2, HP2,_,_,Level2], IdxTas2), pokemon(Name2,_,_,_,HPBase2,_,_,_,_,_,_), HPMax2 is HPBase2 + (2 * Level2) - 2,
    party(3, [Name3, HP3,_,_,Level3], IdxTas3), pokemon(Name3,_,_,_,HPBase3,_,_,_,_,_,_), HPMax3 is HPBase3 + (2 * Level3) - 2,
    party(4, [Name4, HP4,_,_,Level4], IdxTas4), pokemon(Name4,_,_,_,HPBase4,_,_,_,_,_,_), HPMax4 is HPBase4 + (2 * Level4) - 2,
    assertz(maxHP(1, HPMax1)),
    assertz(maxHP(2, HPMax2)),
    assertz(maxHP(3, HPMax3)),
    assertz(maxHP(4, HPMax4)),
    assertz(activeIndex(0)),
    choosePokemon(Return),
    assertz(enemyPokemon(articuno,88,42,49,15)), % PLACEHOLDER
    enemyPokemon(NameY,HPY,_,_,_),
    assertz(maxEnemyHP(HPY)), 
    write('SENTOKASIHIIIIIIII!!!!!!!!!'), nl, nl,
    printStatus,

    % set everything to 0
    assertz(defStatus(0, 0)),
    assertz(defStatus(0, 1)),
    assertz(stunChance(0)).

endbattle :- 
    activePokemon(NameX,HPX,_,_,_),
    enemyPokemon(NameY,HPY,_,_,_),
    ( HPX =< 0, HPY =< 0 -> write('Draw!'), draw
    ; HPX =< 0 -> write(NameY), write(' won the match!'), lose
    ; HPY =< 0 -> write(NameX), write(' won the match!'), win
    ; write('nobody won the match HP left is'), write(HPX), write(' '), write(HPY)
    ), nl,
    retractall(dot(_,_)),
    retractall(defStatus(_,_)),
    retractall(stunChance(_)).

% win:-
%     showmap,
%     catch_win.

% lose:-
%     showmap.

% draw:-
%     showmap.

lifeCheck(Player, Continue):-
    activePokemon(NameX,HPX,_,_,_),
    enemyPokemon(NameY,HPY,_,_,_),
    (   
        HPX > 0, HPY > 0, Player == 1 ->
            Continue is 1,
            nl, write('(Opponent\'s turn.)'), nl
        ;
        HPX > 0, HPY > 0, Player == 0 ->
            Continue is 1,
            nl, write('(Player\'s turn.)'), nl
        ;
        HPX =< 0, HPY > 0 ->
            write(NameX), write(' is down!'), nl,
            choosePokemon(Continue),
            (
                Continue == 1 -> write('(Player\'s turn.)'), nl
                ; true
            )
        ;
        HPY =< 0 ->
            Continue is 0,
            write(NameY), write(' is down!'), nl,
            endbattle
        ; true
    ).

choosePokemon(Continue):-
    party(1, [Name1, HP1,_,_,Level1], IdxTas1),
    party(2, [Name2, HP2,_,_,Level2], IdxTas2),
    party(3, [Name3, HP3,_,_,Level3], IdxTas3),
    party(4, [Name4, HP4,_,_,Level4], IdxTas4),
    (
        HP1 =< 0, HP2 =< 0, HP3 =< 0, HP4 =< 0 ->
            write('No other pokemon to switch anymore!'), nl,
            Continue is 0
        ;   
            Continue is 1,
            write('Choose your pokemon: '), nl, nl,
            (Name1 \== kosong -> write('1. '), write(Name1), write(' [HP = '), write(HP1), write(']'); true), nl,
            (Name2 \== kosong -> write('2. '), write(Name2), write(' [HP = '), write(HP2), write(']'); true), nl,
            (Name3 \== kosong -> write('3. '), write(Name3), write(' [HP = '), write(HP3), write(']'); true), nl,
            (Name4 \== kosong -> write('4. '), write(Name4), write(' [HP = '), write(HP4), write(']'); true), nl,
            read(Idx),
            switchParty(Idx, Success),
            (
                Success == 1 ->
                    retract(activeIndex(_)),
                    assertz(activeIndex(Idx))
                ;
                    party(Idx, [Name,_,_,_,_], IdxTas),
                    choosePokemon(Return)
            )
    ).

damage(SPow, AtkX, DefY, ModifierTipe, Return):-
    % Damage = (PowerSkil * ATKPenyerang / DEFBertahan * 1/5 ) * ModifierTipe
    Return is SPow * ModifierTipe * AtkX / (DefY * 5).

calculateDOTandDEF(Player):-
    (
        Player == 1 ->
            activePokemon(Name,HP,Atk,Def,Level),
            enemyPokemon(NameY,HPY,AtkY,DefY,LevelY),
            NotPlayer is 0
        ; 
            enemyPokemon(Name,HP,Atk,Def,Level),
            activePokemon(NameY,HPY,AtkY,DefY,LevelY),
            NotPlayer is 1
    ),
    (
        dot(Player, 3, 1), dot(Player, 3, 2) -> 
            Mul3 is 2,
            retract(dot(Player, 3, 2)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl,
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ;
        dot(Player, 3, 1) ->
            Mul3 is 1,
            retract(dot(Player, 3, 1)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ;
        dot(Player, 3, 2) ->
            Mul3 is 1,
            retract(dot(Player, 3, 2)),
            assertz(dot(Player, 3, 1)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ; Mul3 is 0
    ), 
    (
        dot(Player, 5, 1), dot(Player, 5, 2) -> 
            Mul5 is 2,
            retract(dot(Player, 5, 2)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl,
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ;
        dot(Player, 5, 1) ->
            Mul5 is 1,
            retract(dot(Player, 5, 1)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ;
        dot(Player, 5, 2) ->
            Mul5 is 1,
            retract(dot(Player, 5, 2)),
            assertz(dot(Player, 5, 1)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ; Mul5 is 0
    ), 
    NewHP is HP - (3*Mul3) - (5*Mul5),

    defStatus(DefMov, NotPlayer),
    (
        DefMov == 1 ->
            NormalDefY is DefY * 10 / 13,
            retract(defStatus(1,NotPlayer)),
            assertz(defStatus(0,NotPlayer))
        ; 
            NormalDefY is DefY
    ),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(Name,NewHP,Atk,Def,Level)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,HPY,AtkY,NormalDefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(Name,NewHP,Atk,Def,Level)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,HPY,AtkY,NormalDefY,LevelY))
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

printStatus:-
    activePokemon(NameX, HPX, AtkX, DefX, LevelX),
    enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
    write('============= YOUR POKEMON =============='), nl,
    write(NameX), write(', HP = '), write(HPX), write(', ATK = '), write(AtkX), write(', DEF = '), write(DefX), nl,
    write('============= ENEMY POKEMON =============='), nl,
    write(NameY), write(', HP = '), write(HPY), write(', ATK = '), write(AtkY), write(', DEF = '), write(DefY), nl.

updateParty:-
    activeIndex(Idx),
    activePokemon(NameX, HPX, AtkX, DefX, LevelX),
    party(Idx,_,IdxTas),
    retract(party(Idx,_,_)),
    assertz(party(Idx,[NameX, HPX, AtkX, DefX, LevelX],IdxTas)).
attack:-
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> poke_attack(1)
                ; write('Pokemon is paralyzed! Unable to attack'), nl
            )
        ; poke_attack(1)
    ),
    calculateDOTandDEF(1),
    printStatus,
    updateParty,
    lifeCheck(1, Continue),
    (
        Continue == 1 -> 
            random(3, 4, Act),
            enemyturn(Act)
        ; endbattle
    ).

defend:-
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> poke_defend(1)
                ; write('Pokemon is paralyzed! Unable to defend'), nl
            )
        ; poke_defend(1)
    ),
    calculateDOTandDEF(1),
    printStatus,
    updateParty,
    lifeCheck(1, Continue),
    (
        Continue == 1 -> 
            random(3, 4, Act),
            enemyturn(Act)
        ; endbattle
    ).

skill(Num):-
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> choose_skill(Num)
                ; write('Pokemon is paralyzed! Unable to use skill'), nl
            )
        ; choose_skill(Num)
    ).

choose_skill(Num):-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    (
        Num == 1 ->
            poke_skill(1, S1), % 1 == skill dari player ke musuh
            calculateDOTandDEF(1),
            printStatus,
            updateParty,
            lifeCheck(1, Continue),
            (
                Continue == 1 -> 
                    random(3, 4, Act),
                    enemyturn(Act)
                ; endbattle
            )
        ; LevelX > 9, Num == 2 ->
            poke_skill(1, S2),
            calculateDOTandDEF(1),
            printStatus,
            updateParty,
            lifeCheck(1, Continue),
            (
                Continue == 1 -> 
                    random(3, 4, Act),
                    enemyturn(Act)
                ; endbattle
            )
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
    write('Enemy chooses to attack!'), nl,
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> poke_attack(0)
                ; write('Enemy is paralyzed! Unable to attack'), nl
            )
        ; poke_attack(0)
    ),
    calculateDOTandDEF(0),
    printStatus,
    updateParty,
    lifeCheck(0, Continue).

enemyturn(2):-
    write('Enemy chooses to defend!'), nl,
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> poke_defend(0)
                ; write('Enemy is paralyzed! Unable to defend'), nl
            )
        ; poke_defend(0)
    ),
    calculateDOTandDEF(0),
    printStatus,
    updateParty,
    lifeCheck(0, Continue).

enemyturn(3):-
    write('Enemy chooses to use skill!'), nl,
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> enemy_choose_skill
                ; write('Enemy is paralyzed! Unable to use skill'), nl
            )
        ; enemy_choose_skill
    ),
    calculateDOTandDEF(0),
    printStatus,
    updateParty,
    lifeCheck(0, Continue).

enemy_choose_skill:-
    enemyPokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    (
        LevelX > 9 ->
            random(1, 3, Snum),
            (
                Snum == 1 -> poke_skill(0, S1) ; poke_skill(0, S2)
            )
        ; poke_skill(0, S1)
    ).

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
    nl, write(NameX), write(' menyerang '), write(NameY), write('!'), nl,
    
    nameTypeEff(NameX, NameY, ModifierTipe), % efektivitas tipe
    damage(1, AtkX, DefY, ModifierTipe, Dmg),
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY), nl, nl,
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,HPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,AtkY,DefY,LevelY)),

                (
                    NameY == mewtwo,
                    NewHPY =< 100,
                    \+ mewtwo_warning_shown ->
                        assertz(mewtwo_warning_shown),
                        nl, mid_fight
                    ; true
                 )

        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,HPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,AtkY,DefY,LevelY))
    ).

poke_defend(Player):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX)
    ),
    nl, write(NameX), write(' dalam posisi bertahan! Defense naik 30% untuk 1 turn.'), nl, nl,
    retract(defStatus(0,Player)),
    assertz(defStatus(1,Player)),
    NewDefX is DefX * 13 / 10,
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,HPX,AtkX,NewDefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,HPY,AtkY,DefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,HPX,AtkX,NewDefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,HPY,AtkY,DefY,LevelY))
    ).

% DAFTAR SKILL
poke_skill(Player, SName):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
            NotPlayer = 0,
            maxEnemyHP(MaxHPY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX),
            NotPlayer = 1,
            activeIndex(Idx),
            maxHP(Idx,MaxHPY)
    ),

    skillPokemon(SName, SType, SPow, SEff),
    nl, write(NameX), write(' menggunakan skill '), write(SName), write('!!'), nl,
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(SType, TipeY, ModifierTipe) ->
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
        ;
            ModifierTipe = 1,
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
    ), % !!!! THIS MIGHT BE WRONG !!!!
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY), nl, nl,
    (
        % Checking for Effects
        SEff == burn ->
            assertz(dot(NotPlayer, 3, 2)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == burn2 ->
            assertz(dot(NotPlayer, 5, 2)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == atk_down ->
            (
                AtkY < 3 -> NewAtkY is AtkY
                ; NewAtkY is AtkY - 3
            ),
            NewHPX is HPX
        ;
        SEff == paralyze ->
            retract(stunChance(0)),
            assertz(stunChance(1)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == heal_sleep ->
            NewAtkY is AtkY,
            NewHPX is HPX * 140 / 100
        ; NewAtkY is AtkY, NewHPX is HPX
    ),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,NewAtkY,DefY,LevelY)),

                (
                    NameY == mewtwo,
                    NewHPY =< 100,
                    \+ mewtwo_warning_shown ->
                        assertz(mewtwo_warning_shown),
                        nl, mid_fight
                    ; true
                )

        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,NewAtkY,DefY,LevelY))
    ).
    


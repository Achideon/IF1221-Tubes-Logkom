% ==========
% FAKTA ====
% ==========
:- dynamic(pokemon/11).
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



% exp_rarity(Rarity, BaseExpUp, BaseExpGain)
% =================================================================
exp_rarity(common, 20, 10).
exp_rarity(rare, 30, 20).
exp_rarity(epic, 40, 30).
exp_rarity(legendary, 50, 40).



% drop_chance(Rarity, BaseCatch, [item-rate,...])
% ===================================================================
drop_chance(common, 40, [pokeball-50, potion-30, super_potion-15, hyper_potion-5]).
drop_chance(rare, 30, [pokeball-50, potion-30, super_potion-15, hyper_potion-5]).
drop_chance(epic, 25, [pokeball-50, potion-30, super_potion-15, hyper_potion-5]).
drop_chance(legendary, 20, [pokeball-50, potion-30, super_potion-15, hyper_potion-5]).



% ==========
% Rules ====
% ==========

% Evolusi
% ===========================================
can_evolve(Name) :-
    pokemon(Name, _, _ , Level, _, _, _, EvolLevel, _, _, _),
    EvolLevel > 0,
    Level >= EvolLevel.

evolve_pokemon(Name) :- 
    pokemon(Name, Rarity, Type, Level, HP, ATK, DEF, EvolLevel, EvolTo, _, _),
    EvolLevel > 0,
    Level >= EvolLevel,
    get_default_skills(EvolTo, Skill1, Skill2),
    retract(pokemon(Name, Rarity, Type, Level, HP, ATK, DEF, EvolLevel, EvolTo, _, _)),
    assertz(pokemon(EvolTo, Rarity, Type, Level, HP, ATK, DEF, 0, none, Skill1, Skill2)),
    write(Name), write(' has evolved into '), write(EvolTo), write('!'), nl.

% Naik Level
% ===========================================
naik_level(Name) :-
    pokemon(Name, Rarity, Type, Level, HP, ATK, DEF, EvolLevel, EvolTo, S1, S2),
    NewLvl is Level + 1,
    NewHP is HP + 2,
    NewATK is ATK + 1,
    NewDEF is DEF + 1,
    retract(pokemon(Name, Rarity, Type, Level, HP, ATK, DEF, EvolLevel, EvolTo, S1, S2)),
    assertz(pokemon(Name, Rarity, Type, NewLvl, NewHP, NewATK, NewDEF, EvolLevel, EvolTo, S1, S2)),
    write(Name), write(' leveled up to level '), write(NewLvl), write('!'), nl,
    (can_evolve(Name) -> evolve_pokemon(Name) ; true).

get_default_skills(Species, S1, S2) :-
    pokemon(Species, _, _, _, _, _, _, _, _, S1, S2).
% Damage
% ===========================================
damage(Power, ATK, DEF, Modifier, Result) :-
    Result is (Power * ATK / DEF * 0.2) * Modifier.

% Modifier Tipe
% ===========================================
modifier_tipe(T1, T2, M) :- efektif(T1, T2, M), !.
modifier_tipe(_, _, 1).

% EXP butuh naik
% ===========================================
exp_naik(Rarity, Level, Exp) :- exp_rarity(Rarity, Base, _), Exp is Base * Level.
exp_diberikan(Rarity, Level, Exp) :- exp_rarity(Rarity, _, Base), Exp is Base + Level * 2.


:- dynamic(battle_state/2).
:- dynamic(battle_status/2).
:- dynamic(battle_hp/2).


<<<<<<< HEAD
=======
startbattle(Ourpokemon, EnemyMon) :-
    assertz(battle_state(Ourpokemon, EnemyMon)),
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


>>>>>>> origin/fahd

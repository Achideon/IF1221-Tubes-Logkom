:- include('map.pl').
:- include('ascii.pl').
:- include('helpermain.pl').


mewtwob :- 
    clear, 
    type_string('Hey...'),
    type_string('WHATS GOING ON?????'),
    type_string('AAAAAAAAAAAAAAAAAAAAAAAAAAA'),
    ascii_falling, sleep(1.5),
    clear,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    clear,
    type_string('Ore...wa...dokoda!?'), sleep(1),
    clear,
    type_string('???? : ROAAAAAARRR'), sleep(1),
    clear,
    nl,
    type_string('Unknown Pokemon appeared!'),
    ascii_mewtwo,
    type_string('YOU...'),
    type_string('ITS YOU!!!!!!!'), 
    type_string('You...'),
    type_string('You killed my parents...'),
    type_string('my grandparents...'), 
    type_string('I promised them i will avenge you...'),
    type_string('MewTwo : HEHEHEHEHEHEEHHEHEHEH'), 
    type_string('MewTwo : then BRING IT ON!!!!!'), 
    clear, sleep(0.5),
    ascii_fight.


mid_fight :-
    clear,
    type_string('You are a strong one, I will admit that...'),
    clear,
    type_string('(I dont know how much longer I can hold on, but I have to fight...)'),
    type_string('(I have to...)'),
    clear,
    type_string('MewTwo : You are just like your father, you are weak'),
    type_string('MewTwo : You are so pathetic with your little friends, do you really think you can beat me?'),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output, nl,
    type_string('ha..'),
    type_string('HAHAHAHAHAHAHAHAHAHAHAHHA'),
    clear,
    type_string('MewTwo : WHATS SO FUNNY????!!!'), nl,
    ascii_insane, nl, nl,
    type_string('MewTwo : (what is going on with him, his aura suddenly changed)'),
    type_string('MewTwo : (i feel a huge bloodlust from him, could..)'),
    type_string('MewTwo : (could it be!?)'),
    type_string('MewTwo : DID YOU JUST EVOLVED!!!'),
    clear,
    type_string('HAHAHAHAHAAAAHAHAHAHAHAHAHAHAHAHAHAH'),
    type_string('MewTwo : DONT THINK YOU COULD WIN THAT EASILY!!!'),
    type_string('In all the heavens and the earth, I alone am the honored one.'),
    type_string('MewTwo : What...what are you trying to say???'),
    type_string('a mere lowlife like you would not understand'),
    type_string('MewTwo : dont think so highly of yourself, in the end you are just a human'),
    type_string('sure i am, but still'), sleep(0.5), nl , nl,
    ascii_gojo.

%end_fight :- 
%        type_string('How...'),
%        type_string('How did you ')



# Final Project Self-Evaluation

Self Evaluation for Final Project, based on Bug Fables & Paper Mario

## Tehcnical Masteries

Technical Mastery: State Design Pattern

The way my enemies work is that they are managed with the state pattern from (https://gameprogrammingpatterns.com/state.html). There are 5 states which each enemy uses in and out of battle:

- Moving
- Waiting
- InBattle
- Chasing
- Recovering

It uses an enum with a match statement, where the data of every state can be mixed into a single class. How it works goes as this; Walk to enemy -> enemy switches from wander (patrol) to chase -> touch to start a battle -> flee -> waits (recover) before it patrols again. It works with the navigation server too

Technical Mastery 2: Navigation Sever

When an enemy wants to chase the player, it asks NavigationServer3D.map_get_path for a path to the player several times per second, and runs to the next point. Each level has a baked platform that allows the enemy to see where it can and cannot go, thus covering the whole ground it can walk on.

## Final Project

I (Caleb Wilson) have met all user story requirements for the final project and therefore have earned an A.
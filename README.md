## Introduction
Hello, everyone.

This is the de-compiled source code of one of my previous games, [Pistol Boost](https://teiple.itch.io/pistol-boost), developed on the Godot Engine version 4.1. You can find more information about it on the game's itch.io page.

Back in October, 2023, when I started working on this game, I unfortunately didn't setup any kind of Version Control for the game. Up until recently when it sparked my interest that I wanted to re-make the game from scratch, I had to use [gdsdecomp](https://github.com/GDRETools/gdsdecomp) to restore my source code and assets for references.

This repository, however, didn't fully restore the original project. To comply with the asset providers' licenses - both explicit and ambiguous - I had to leave out the fonts and some of the sound assets. Currently excluding the sounds from [Wilkin Games](https://wilkingames.itch.io/), all of the textures and models are made by hand by me.

The project is **not guaranteed to run**.

## Details
I hope some of the source code available here would be a good reference material to you, either that you are making a similar arena game or not. Although some of these code are from very armature era of mine, I was still proud of it. At least back then I got one or two games done at all XD.

Overall, the game has one map and different placements of enemies throughout waves, further waves introduce more enemy archetypes. There are 5 enemy types, all the names are made up during my development back then:
- T1  : Turret - a static enemy unit that shoots at you on sight
- R1  : Robot trooper - moves back and forth between two edges of a platfrom to approach and shoots at you on sight
- WS1 : Wall Crawler - should be "WC1" shouldn't it? This guy crawls on contiguous walls and deals damage on contact
- D1  : Drone - it moves in the air and shoots beams at you on sight
- LM1 : Land Mine or Laser Mine - this one is an annoying one, it has a shield that normally closes when it moves periodically around on a platform, and it is invincible in this state. It only stops and opens up the shield during a vertical laser beam cast, that is when you moving on top of it, so killing it requires you to move into its attack range and potentially get hit.

Enemy AI logic is handled under `src/scripts/ai` using state-machines. Each enemy type defined all of its state scripts in each of its folder, for example the turret defined: `T1/Base.gd`, `T1/AimAndShoot.gd`, `T1/Die.gd`. The state-machine is expanded upon GDQuest's hierachical state-machine template (I could not find the original source any more, sorry).

During fighting, when destroying an enemy, either a power-up, or a repair tool, or nothing would drop. Power-ups give you more interesting primary firing modes, there are 5 primary firing modes. They are defined directly as enum inside `src/scripts/Fire_Mode.gd`, there you can also find configuration for each mode's trail color and maximum ammo:
+ Normal         : Basic single firing
+ Enemy Piercing : Bullets can fly through multile enemies at once, but I found it rarely useful, because enemies hardly line up, so in final hours I just make it deal massive damage
+ Wall Bouncing  : Bullets bounce off walls and magically aim at enemies upon bouncing off surfaces at an angle, maximum bounce count is 2
+ Wall Piercing  : Bullets can going through walls to hit enemies, inspired by Metroid's Wave Beam
+ Teleporter     : Allows you to teleport to where you aims, I ended up scrapping this because of visual jumps it caused 
+ Full Automatic : Continuously firing bullets at a fast rate. Due to its siginicant built up recoil, it can help you get out of troubles quickly
+ Multi : 3 bullets leaving the barrel in parallel on each shot. Intially it's quite OP because I didn't tweak each bullet damage, I then  lowered the damage down and now it's kinda weak and boring

All player bullets are hitscan. The bullet behavior is defined inside `src/scripts/WeaponRaycast.gd`, it is just simple switch-case for weapon input, bullet spawning and hit handling.

Repair tool is what restores your health during combat, but normally it has a small chance of spawning, only when your health in critical - at less than 50% of maximum health - does it has a higher chance of appearing. That is a small logic inside  `src/scripts/powerups/PowerupManager.gd`.

For wave design, I had a half-baked editor tool for me to place spawning markers onto the map, it spreads across 2 scripts:
+ `EnemySpawner`: A visible indicator on the map to hold and show which enemy types would be spawning at that specific spot.
+ `EnemySpanwerManager`: Upon a wave, it loops through the list of EnemySpawner and choose a random enemy type from the list to spawn at that spawner position. Inside editor, it helps previewing the spawning positions of each wave.

This is a simple highscore chasing game, the highscore is saved locally on the player machine along with the game settings. All of this  is handled together inside: `src/scripts/Global.gd` 

I won't go into much more details from here. I hope you already got a good image of the core gameplay implementation.

## Misc/FAQ
Q: Why do I want to re-make this?
A: The reasons are quite nuance. But to put it simply, Pistol Boost was one of the few games I made that had both a clear gameplay loop and development goal. The scope of the game was clear, and had potential to expand by having more arenas, more enemy types and more entertaining firing modes. Comparing to my vague dream project - an FPS with a story - which I had spent to much time re-implemented basic mechanics over again and over again, I think Pistol Boost gave me me clear end goal that I can strive towards.

Q: Why did I want to re-make it from scratch and not in higher version of Godot?
A: I still loves Godot. It's a fast, light-weight and efficient game engine. The decision came from me desiring a deeper understand on low-level programming concepts. That requires a thinner and more transparent abstraction ontop of what a game engine usually built upon.

Additionally, during my school projects and personal discoveries, I got exposed to more and more modern programming languages, along with more programming language concepts, such as generics, unions, optionals, interfaces, stuff that I didn't know I need for type-safety and maintability of my code. Godot is still trying to improve their GDScript, and the result in recently years were very impressive. But a deeper look into the development of GDScript painted a picture, that the language has reached a point where any development for a stronger type-system cannot be reliably continue without a massive refactor not only for the language itself but the engine as well, due to how the language designed around Variant type. This would take a lot of consideration, time, potentially cause breaking changes. It's a tough nut to crack.

Then why not use modern C# that Godot officially supports? I just don't feel like using an OOP language anymore. My day job is with Unity and C#, and I feel like the language is complex for a good cause, but not suitable for my hobby game development. The language abstracts a lot of things away from you and makes a lot of non-trivial operations *look trivial*, for example creating a formatted interpolated string or a lambda as a delegate, all of these require heap allocation. Combined with the garbage collector periodically cleaning things up, you suddenly have very little information about what actually happens under your code. It's great for game-design-centric developers where game logic matters than granular application behavior. But the latter is the direction I want to take from now on.
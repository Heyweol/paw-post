# Paw Post

CS 415 4-Credit Individual Project Proposal

## Technology

Paw Post will be developed as a 3D web game using Godot 4 and GDScript. It will use Godot's Compatibility renderer so that the final game can run in a web browser. The game takes place in a small, fixed-camera, low-poly diorama of an animal post office containing a conveyor belt, a stamping machine, a stamp desk, and storage shelves. One base environment will be used for the whole game, while the belt speed, parcel types, and available stamps change as the player's score grows. Parcels will move along the belt on a predetermined path instead of using complex dynamic navigation.

## LLM

I will use Cursor's AI coding assistant to generate and explain GDScript, explain Godot APIs, analyze error messages, and suggest possible corrections. I will write, integrate, run, test, and revise all suggested code myself. Meshy will be used to create at least one low-poly 3D mesh, with the main candidate being the cat worker character. Other image-generation tools may be used for the stamp icons, textures, and visual references. I will save my chat transcripts and maintain a list of AI-generated assets. For each significant AI-assisted task, I will record what the tool produced, whether it worked on the first attempt, and what corrections were necessary.

## Game Genre

Paw Post is a 3D fixed-camera casual arcade game with timing, sorting, and light comedy. Its visual style is inspired by cozy miniature diorama games, using warm lighting, pastel colors, and chunky low-poly models. The structure is similar to an endless runner: parcels arrive continuously, the belt gradually speeds up, and the player must react quickly and accurately to keep a combo going. Instead of dodging obstacles, the player works as a cat in an animal post office, stamping each parcel with the postmark of the animal it is addressed to before it leaves the line. The idea comes from my own home. I live with two cats, Jose and Isa, and the main character is based on Jose to celebrate his recovery from heart disease. Because we are a cat family, most of the packages that arrive at our door are cat supplies such as food, treats, toys, and litter, so I thought it would be fun to turn the tables and have a cat working at the post office, shipping parcels to other animals.

## Goals

The player controls a cat worker and tries to earn as much money as possible during one shift before losing all five hearts. Every parcel carries an address label showing its recipient: a cat, a dog, a rabbit, or a bird. When a parcel passes under the stamping machine, the player must select the matching animal postmark and stamp it. Some parcels arrive damaged, with torn cardboard or visible holes, and cannot be shipped; these must be sent down the DROP hatch instead of being stamped. As the score grows, the belt speeds up, parcels arrive closer together, and new recipient animals are added, so the shift becomes harder over time. The best score is saved so the player can try to beat it.

## Actors

The main actor is the player-controlled cat worker, which stands at the stamp desk, turns toward the selected button, and presses it with its paw. Parcel actors include normal parcels addressed to each animal, damaged parcels that must be dropped, and occasional golden express parcels that move faster and are worth extra money. Machine actors include the conveyor belt, the stamping machine with its pressing head and highlighted stamping zone, the row of stamp buttons (cat, dog, rabbit, bird, and DROP), and the DROP trapdoor beneath the belt. Environment actors include the entry tunnel where parcels appear, the storage shelves, and the route monitor, which shows which recipient animals are currently active. All objects will share a consistent low-poly style.

## Mechanics

The player uses A and D to move the selection between the stamp buttons, and Space to activate the selected button. The player must press Space while a parcel is inside the highlighted stamping zone, so timing matters. A successful stamp makes the machine head press down and print the chosen animal postmark on the parcel, and selecting DROP opens the trapdoor so the parcel falls into the bin. Correct actions award money, and consecutive correct parcels increase a combo multiplier; express parcels pay double. Stamping the wrong animal, or stamping a damaged parcel, removes money and resets the combo. A parcel that leaves the zone without any action costs one heart, and losing all five hearts ends the shift. Every few correct parcels the belt speeds up, and at set score thresholds the rabbit and bird routes and their stamp buttons are unlocked. A minimal UI displays the remaining hearts, money, combo, and control hints, and a game-over screen shows the final and best scores.

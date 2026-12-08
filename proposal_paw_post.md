# Paw Post

CS 415 4-Credit Individual Project Proposal (Revised)

## Technology

Paw Post will be developed as a 3D web game using Godot 4 and GDScript. It will use Godot's Compatibility renderer and the single-threaded Web export so that the final game runs directly in a web browser and can be hosted as a static website. The game takes place in a small, fixed-camera, low-poly post office sorting room. A conveyor belt carries parcels out of an entry tunnel, through a stamping machine, and on toward the shipping area. On the left side, the cat worker stands at a desk with a row of large stamp buttons. Parcels move along a fixed path on the belt, so no dynamic navigation is required.

## LLM

I will use Cursor's agentic coding mode (powered by Claude) as my primary development tool. The agent will generate the Godot project structure, scenes, and GDScript code from my design instructions, and I will run, playtest, and review the results and request revisions where needed. Meshy will be used to generate and rig the main character, the cat worker. The remaining props (conveyor belt, stamping machine, parcels, buttons, furniture) come from Kenney's free CC0 model packs, and an AI image-generation tool will be used for the concept art and the animal stamp icons. I will save all chat transcripts and maintain a list of AI-generated assets. For each significant AI-assisted task, I will record what the tool produced, whether it worked on the first attempt, and what corrections were necessary.

## Game Genre

Paw Post is a 3D fixed-camera casual arcade game with a timing and sorting focus. Its visual style uses warm lighting, pastel colors, and chunky low-poly models, like a cozy miniature diorama. The structure is similar to an endless runner: parcels arrive continuously, the belt gradually speeds up, and the player must react quickly and accurately to keep a combo going. Instead of dodging obstacles, the player works as a cat in an animal post office, stamping each parcel with the postmark of the animal it is addressed to before it leaves the line.

## Goals

The player tries to earn as much money as possible during one shift before losing all three hearts. Every parcel carries an address label with a picture of its recipient: a cat, a dog, a rabbit, or a bird. When the parcel passes under the stamping machine, the player must choose the matching animal postmark and stamp it. Some parcels arrive damaged, with torn cardboard or visible holes, and cannot be shipped; these must be sent to the DROP bin instead of being stamped. Correct stamps earn money, and consecutive correct parcels increase a combo multiplier. Stamping the wrong animal, or stamping a damaged parcel, costs money and resets the combo. Letting a parcel pass the machine without any action loses one heart, and the shift ends when all three hearts are gone. As the score grows, the belt speeds up, parcels arrive closer together, and new recipient animals are added, so the game becomes harder over time. The best score is saved locally so the player can try to beat it.

## Actors

The main actor is the player-controlled cat worker, who stands at the stamp desk, turns toward the selected button, and presses it with a paw animation. Parcel actors include normal parcels addressed to each animal, damaged parcels that must be dropped, and occasional golden express parcels that move faster and are worth extra money. Machine actors include the conveyor belt, the stamping machine with its pressing head and highlighted stamping zone, the row of stamp buttons (cat, dog, rabbit, bird, and DROP), and the DROP trapdoor that opens beneath the belt. Environment actors include the entry tunnel where parcels appear, the storage shelves around the room, and the route monitor behind the belt, which shows which recipient animals are currently active.

## Mechanics

The player uses A and D to move the selection between the stamp buttons on the desk, and Space to activate the selected button. When Space is pressed while a parcel is inside the highlighted stamping zone, the machine head presses down and prints the chosen animal postmark onto the parcel; if DROP is selected, the trapdoor opens and the parcel falls into the bin. Pressing Space when no parcel is in the zone does nothing except play the machine animation, so timing matters. After being processed, stamped parcels continue down the belt toward shipping and dropped parcels disappear into the bin. A correct action earns money multiplied by the current combo; a wrong stamp or stamping a damaged parcel deducts money and resets the combo; a parcel that leaves the zone without any action removes one heart. Express parcels move faster and pay double. Every few successful parcels, the belt speed increases, and at set score thresholds a new recipient animal and its stamp button are unlocked. A minimal UI shows the remaining hearts, the current money score, the combo multiplier, and the control hints, and a game-over screen shows the final score, the best score, and a restart option.

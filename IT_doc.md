<div align="center">
    
**Software Implementation and Testing Document**
 
**For**
 
**Group Metroidvania**
 
Version 3.0
 
**Authors**:
 
Skyler Haas

Raul Medrano
 
Armani Ruiz
 
Evan Treadwell
 
John Wibert
</div>

---

1. Programming Languages

Our project uses GDScript, which is heavily inspired by Python. GDScript was used to write all our scripts for our player character, enemy behavior, etc. GDScript is built into the game engine we chose to develop our project with.

---

2. Platforms, APIs, Databases, and other technologies used

This project was developed entirely within the Godot game engine. There are no network connectivity features in our game as it is exclusively a single player experience, so we have no need for APIs or databases. All artwork for the game either uses stock placeholders found online or was drawn by our artist using simple drawing programs like MS Paint.

---

3. Execution-based Functional Testing

FR 1 was primarily tested by running the main "world" scene in Godot. Doing this initializes the player in the opening area of the map and allows them to progress through the game, obtain upgrades, and traverse the interconnected levels as would be intended in the final game. We also used a debug menu that allows a developer to instantly unlock any ability anywhere in the world, allowing for even more rapid fire testing. With testing we have mostly focused on assessing the overall game feel and progression rather than stress testing or intentional trying to "break" the game. FR 2 was tested by running the project's main scene in Godot after any changes, tweaks, or additions were made to the player character's moveset (which did not happen very often during the third increment). There is also a designated testing area in a separate scene in which the player can freely move around, jump between platforms, and interact with enemies to test any changes.

---

4. Execution-based Non-Functional Testing

As mentioned in the previous section, we used Godot's built in "run scene" feature to test things like movement feel and controls frequently as changes were made, as well as testing level playability and readability as levels/areas were being finalized. For maintainability and organization, each team member worked on their own branch on GitHub, and we got into the habit of making new scenes when building new elements or features (e.g. developing a new enemy) to test individually in Godot. This reduced chances of merge conflicts occurring and allowed us to easily incorporate the most important changes into the main scene.

---

5. Non-execution-based Testing

As we finalized the various features of our project and significant team member contributions were pushed to the main branch of our repository throughout the third increment, most non-execution-based testing have been performed via pull requests requiring multiple reviewers on GitHub. In addition to this, we communicated frequently on Discord, using the VC feature to demo new features to each other and mutually determine whether the associated code is safe, optimal, and readable.

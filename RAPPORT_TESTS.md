# Rapport de validation hors jeu
Date : 26/12/2026. Aucun lancement du jeu, de ViceHook ou de VISE.

## VISE — validateur officiel (main)
~~~
OK: scanned 1 .luau file(s) (36 native name(s), 0 64-bit hash(es)) - 0 error(s), 0 warning(s) [strict]
~~~

## Compilation Luau 0.751
~~~
PASS — compilation Luau
~~~

## Simulation VISE — texlua
~~~
PASS bad slope
PASS cancel pending
PASS create / F8 / duplicate F7
PASS distance cleanup
PASS effect failure rollback
PASS incompatible loader
PASS missing asset timeout
PASS missing ground
PASS missing model
PASS reload active
PASS second spawn failure rollback
PASS spawn refusal
PASS timeout followed by late completion
PASS vehicle refusal
PASS 14/14
~~~

## Simulation ViceHook — texlua
~~~
PASS create duplicate F7 and F8
PASS distance
PASS unload
PASS failure car
PASS failure ground
PASS failure asset
PASS failure fx
PASS failure model
PASS failure spawn
PASS 9/9
~~~

Les mocks vérifient les transitions et le nettoyage logique. Ils n’émulent pas le moteur, la physique, le chargement effectif des modèles, l’ABI native ou le rendu. Le script ViceHook est chargé par Lua 5.3 (texlua), et n’a pas été exécuté dans le runtime Lua 5.4 de ViceHook.

## v0.2.0 — touches personnalisables

Tests simulés supplémentaires, aucun test en jeu.
\`\`\`
PASS bad slope
PASS cancel pending
PASS create / F8 / duplicate F7
PASS custom bindings
PASS distance cleanup
PASS effect failure rollback
PASS incompatible loader
PASS missing asset timeout
PASS missing ground
PASS missing model
PASS reload active
PASS second spawn failure rollback
PASS spawn refusal
PASS timeout followed by late completion
PASS vehicle refusal
PASS 15/15
PASS create duplicate F7 and F8
PASS distance
PASS unload
PASS failure car
PASS failure ground
PASS failure asset
PASS failure fx
PASS failure model
PASS failure spawn
PASS custom bindings
PASS 10/10
\`\`\`

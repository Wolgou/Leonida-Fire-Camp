# Recompiler les extensions

Depuis la racine du dépôt, utiliser LLVM-MinGW x64 (testé avec la distribution msvcrt 20261215), C++20 et les en-têtes publics. Définir VISE et KERO avec les chemins des dépôts correspondants.

- [VISE](https://github.com/letilav0/VISE/tree/7dfdc11b2123dc3cf6a613cf1873e6679faa2f30/sdk/include) pour vise.h et vise.hpp.
- [Kerosene](https://github.com/ACDevkit/Kerosene/tree/b811081d50ae3c2062f5ef79d50c26043cdca6e1/include) pour kerosene_addon.h.

```sh
mkdir -p hybrid/bin
x86_64-w64-mingw32-clang++ -std=c++20 -Os -Wall -Wextra -Werror -static -s -shared -I"$VISE/sdk/include" hybrid/src/camera.cpp -o hybrid/bin/Leonida_camera.asi
x86_64-w64-mingw32-clang++ -std=c++20 -Os -Wall -Wextra -Werror -static -s -shared -I"$KERO/include" hybrid/src/kerosene.cpp -o hybrid/bin/Leonida_kerosene.asi
g++ -std=c++20 -I"$VISE/sdk/include" hybrid/tests/camera_test.cpp -o /tmp/camera-test && /tmp/camera-test
g++ -std=c++20 native/tests/test_campfire.cpp -o /tmp/camp-test && /tmp/camp-test
```

Le fichier kerosene.cpp inclut le code source de l’adaptateur ViceHook sous LC_KEROSENE pour exclure le point d’entrée historique. Ne pas lier une seconde copie de plugin.cpp. Le test caméra simule l’ABI VISE. Le test du contrôleur simule les services du jeu.

# Imported baseline

The Lua, TOC, bindings, TGA and mock suite are byte-identical to the local v0.1.1-alpha baseline (verified Git blob hashes). The Russian user guide corrects the stale 46-test count to 58 and clarifies name ambiguity. Do not equate this import with a new gameplay fix or CurseForge release.

```
9f6bcb9cb643cc1eefbf1f3fde47a6fa2bd713c7  Nemesis/Battles.lua
22e4c4504f2d85cbb596cc395b7f2d10254606d1  Nemesis/Core.lua
180487b36feb52db01b78c5cf68b3d7473450e1e  Nemesis/Detection.lua
44f05ac8963d00b9ee9b86119cd98c5de6d747ad  Nemesis/UI.lua
6af8ed7b5dc968e23eec2c0d7758c1bd63c7fc6a  Nemesis/Nemesis.toc
1f52fe03900b26772d7fddcbc461cc6947479276  Nemesis/Bindings.xml
e0eedc06c33f2a39ab12be518180e06cceae86bf  Nemesis/Media/Logo.tga
c1799e323861015ac0cbefa7b3ecde67a325442a  Nemesis/CHANGELOG.txt
6da49a225e1c3978faf8e262b602e83912c018a7  tests/mock.lua
```

The previous 0.1.0-alpha was superseded by 0.1.1-alpha; the live feedback from 0.1.0 is in TESTING.md. Original design is a dark, minimalist concept; actual UI is the source. The large initial mockup and the separately generated 512px CurseForge listing PNG are not necessary for the runtime and are not part of this source import. The original in-game TGA is included; a listing logo can be generated from it.

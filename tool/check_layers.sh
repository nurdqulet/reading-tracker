#!/usr/bin/env bash
# Prints nothing when the layers are clean.
# 1. Only core/api and repositories may import package:http.
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart
# 2. Models, repositories and core/api never import Flutter widgets.
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api
# 3. Only env.dart reads --dart-define.
grep -rl "fromEnvironment" lib/ | grep -v core/env.dart
exit 0

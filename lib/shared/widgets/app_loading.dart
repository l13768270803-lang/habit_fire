/// 跨页面共用的加载指示。
library;

import 'package:flutter/material.dart';

/// 居中转圈，用于等待认证或列表。
class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

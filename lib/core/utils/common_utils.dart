void doAfterBuild(Function() callback) async {
  await Future.delayed(Duration.zero, callback);
}

class CommonUtils {}

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_strings.dart';
import '../models/test_result_model.dart';

abstract class StatisticsLocalDataSource {
  Future<List<TestResultModel>> getTestResults();
  Future<void> saveTestResult(TestResultModel result);
}

class StatisticsLocalDataSourceImpl implements StatisticsLocalDataSource {
  @override
  Future<List<TestResultModel>> getTestResults() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppStrings.testResultsKey) ?? [];
    return list
        .map((s) => TestResultModel.fromJson(
              json.decode(s) as Map<String, dynamic>,
            ))
        .toList();
  }

  @override
  Future<void> saveTestResult(TestResultModel result) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppStrings.testResultsKey) ?? [];
    list.add(json.encode(result.toJson()));
    if (list.length > AppStrings.maxSavedResults) list.removeAt(0);
    await prefs.setStringList(AppStrings.testResultsKey, list);
  }
}

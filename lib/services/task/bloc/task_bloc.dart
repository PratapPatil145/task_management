import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:appscrip_task_management/api/dio_client.dart';
import 'package:appscrip_task_management/main.dart';
import 'package:appscrip_task_management/services/task/model/task_list_model.dart';
import 'package:appscrip_task_management/view/utility/Utils.dart';
import 'package:appscrip_task_management/view/utility/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rxdart/rxdart.dart';
import 'package:http/http.dart' as http;

class TaskBloc {
  final BehaviorSubject<List<Result>> mainListBS =
      BehaviorSubject<List<Result>>();
  List<Result> mainList = [];
  List<Result> filterList = [];
  getTaskList({
    required bool dbCall,
    BuildContext? context,
    String? searchText,
  }) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    if (dbCall) {
      filterList = [];
      try {
        if (await Utils.isNetWorkConnected()) {
          final response = await DioClient(Dio()).get(
            "https://jsonplaceholder.typicode.com/todos",
            options: Options(headers: {'Accept': 'application/json'}),
          );
          // final response = await http.get(
          //   Uri.parse("https://jsonplaceholder.typicode.com/todos/"),
          //   headers: {
          //     'Accept': 'application/json',
          //     'User-Agent': 'FlutterApp/1.0',
          //   },
          // );

          if (response != null) {
            Map<String, dynamic> map = {"result": response.data};
            TaskListModel model = TaskListModel.fromJson(map);
            List<Result>? mainList = model.result;
            filterList = mainList!;
          } else {
            TaskListModel();
          }
        } else {
          Utils.showToast("No Internet Connection");
          TaskListModel();
        }
      } catch (e) {
        Utils.showLog("Error in response API", e.toString());
        TaskListModel();
      }
    }
    List<Result> tempList = [];
    if (!Utils.checkString(searchText ?? "")) {
      filterList.forEach((model) {
        if (!(!Utils.checkString(searchText ?? "") &&
            !(model.title.toString().toLowerCase().contains(
                  searchText ?? "".toLowerCase(),
                ) ||
                model.title.toString().toLowerCase().contains(
                  (searchText ?? "").toLowerCase(),
                )))) {
          tempList.add(model);
        }
      });
    } else {
      tempList = filterList;
    }

    mainListBS.sink.add(tempList);
  }

  deleteTask({required taskID}) async {
    try {
      if (await Utils.isNetWorkConnected()) {
        final response = await DioClient(Dio()).delete(
          "${Endpoints.taskUrl}/$taskID",
          options: Options(headers: {'Accept': 'application/json'}),
        );

        if (response.statusCode == 200) {
          Utils.showToast("Task Delete Successfully ..");
        } else {
          Utils.showToast("Something Went Wrong.");
        }
      } else {
        Utils.showToast("No Internet Connection");
        TaskListModel();
      }
    } catch (e) {
      Utils.showToast("Something Went Wrong.");

      TaskListModel();
    }
  }

  updateTask({
    required String title,
    required String disc,
    String? dueDate,
    String? priority,
    String? status,
    String? assignTask,
  }) async {
    try {
      Map<String, dynamic> body = {
        "title": title,
        "description": disc,
        "dueDate": dueDate,
        "priority": Utils.getBlankIfNull(priority.toString()),
        "status": Utils.getBlankIfNull(status.toString()),
        "assignedTask": Utils.getBlankIfNull(assignTask.toString()),
      };
      if (await Utils.isNetWorkConnected()) {
        final response = await DioClient(Dio()).put(
          Endpoints.taskUrl,
          data: body,
          options: Options(headers: {'Accept': 'application/json'}),
        );

        if (response.statusCode == 200) {
          Utils.showToast("Task Updated Successfully ..");
        } else {
          Utils.showToast("Something Went Wrong.");
        }
      } else {
        Utils.showToast("No Internet Connection");
        TaskListModel();
      }
    } catch (e) {
      Utils.showToast("Something Went Wrong.");

      TaskListModel();
    }
  }

  creteTask({
    required String title,
    required String disc,
    String? dueDate,
    String? priority,
    String? status,
    String? assignTask,
  }) async {
    try {
      Map<String, dynamic> body = {
        "title": title,
        "description": disc,
        "dueDate": dueDate,
        "priority": Utils.getBlankIfNull(priority.toString()),
        "status": Utils.getBlankIfNull(status.toString()),
        "assignedTask": Utils.getBlankIfNull(assignTask.toString()),
      };
      if (await Utils.isNetWorkConnected()) {
        final response = await DioClient(Dio()).post(
          Endpoints.taskUrl,
          data: body,
          options: Options(headers: {'Accept': 'application/json'}),
        );

        if (response.statusCode == 200) {
          Utils.showToast("Task Created Successfully ..");
        } else {
          Utils.showToast("Something Went Wrong.");
        }
      } else {
        Utils.showToast("No Internet Connection");
        TaskListModel();
      }
    } catch (e) {
      Utils.showToast("Something Went Wrong.");

      TaskListModel();
    }
  }
}

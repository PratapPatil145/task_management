import 'package:flutter/material.dart';
import 'package:appscrip_task_management/services/profile/bloc/profile_bloc.dart';
import 'package:appscrip_task_management/services/profile/model/entry_mdel.dart';
import 'package:appscrip_task_management/services/profile/ui/profile_screen.dart';
import 'package:appscrip_task_management/services/task/bloc/task_bloc.dart';
import 'package:appscrip_task_management/services/task/model/task_list_model.dart';
import 'package:appscrip_task_management/services/task/ui/task_form.dart';
import 'package:appscrip_task_management/view/components/common_button.dart';
import 'package:appscrip_task_management/view/components/common_text.dart';
import 'package:appscrip_task_management/view/components/search_widget.dart';
import 'package:appscrip_task_management/view/utility/app_images.dart';
import 'package:appscrip_task_management/view/utility/constant_color.dart';
import 'package:appscrip_task_management/view/utility/utils.dart';
import 'package:cached_network_image/cached_network_image.dart';

class Task {
  final String title;
  final String description;
  final DateTime dueDate;
  final String priority;
  final String status;
  final String assignedUser;

  Task({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.assignedUser,
  });
}

List<String> userList = ["Alice", "Bob", "Charlie"];

class TaskListPage extends StatelessWidget {
  final List<Task> tasks;

  TaskListPage({required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Colors.blue.shade100, Colors.yellow.shade300],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "Tasks",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(task.title),
                        subtitle: Text(
                          '${task.description}\nDue: ${task.dueDate.toLocal()}',
                        ),
                        trailing: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Priority: ${task.priority}'),
                            Text('Status: ${task.status}'),
                          ],
                        ),
                        onTap: () {
                          // Navigate to edit page
                        },
                        onLongPress: () {
                          // Delete Task
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to TaskFormPage for creation
                  },
                  child: Text("Add New Task"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskMainList extends StatefulWidget {
  const TaskMainList({super.key});

  @override
  State<TaskMainList> createState() => _TaskMainListState();
}

class _TaskMainListState extends State<TaskMainList> {
  TaskBloc taskBloc = TaskBloc();

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  void dispose() {
    super.dispose();
  }

  init() async {
    ///  User ID not available in login API Response so add the user ID by default 1
    ProfileBloc().getProfileDetails(userID: "1");
  }

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.bottomRight,
              transform: const GradientRotation(7),
              colors: <Color>[Colors.blue.shade100, Colors.yellow.shade300],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // SizedBox(height: Utils.getSize(20)),
              appBar(context),
              searchBox(),

              SizedBox(height: Utils.getSize(20)),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await taskBloc.getTaskList(dbCall: true, context: context);
                    setState(() {});
                  },
                  child: list(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Container appBar(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(Utils.getSize(24)),
      child: Row(
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(width: Utils.getSize(8)),
          Expanded(
            flex: 4,
            child: CommonText(
              text: "TaskList",
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            flex: 0,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              },
              child: SizedBox(
                height: Utils.getSize(42.0),
                width: Utils.getSize(42.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: CachedNetworkImage(
                    imageUrl:
                        ProfileEntryModel().profileModel.data?.avatar
                            .toString() ??
                        "",
                    fit: BoxFit.fill,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    errorWidget: (context, url, error) =>
                        Image.asset(AppImage.profileDummy),
                    // Image.asset("assets/profile_dummy.png"),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget searchBox() {
    return SearchBoxWidget(
      searchController: searchController,
      hintText: "Search",
      isFilterShow: false,
      onChanged: (value) {
        showClearButton(value);
        // taskBloc.ddFilter.searchText = value;
        if (Utils.checkString(value)) {
          taskBloc.getTaskList(dbCall: false, context: context);
        }
        taskBloc.getTaskList(
          dbCall: false,
          context: context,
          searchText: value,
        );
      },
      suffix: !Utils.checkString(searchController.text.toString())
          ? InkWell(
              onTap: () {
                searchController.text = "";
                taskBloc.getTaskList(
                  dbCall: false,
                  context: context,
                  searchText: searchController.text,
                );
                setState(() {});
              },
              child: Icon(Icons.cancel_outlined),
            )
          : null,
      filterColor: ConstantColors.black,
      onFilter: () async {},
    );
  }

  bool cleartext = false;

  void showClearButton(String value) {
    if (value.isNotEmpty) {
      cleartext = true;
    } else {
      cleartext = false;
    }
    setState(() {});
  }

  int filterCount = 0;
  Map<String, List<String>> selectedItems = {
    // 'geofencing': ['Pending', 'Completed'],
    // 'state': ['Maharashtra'],
    // 'village': ['Saswad'],
  };

  list() {
    return StreamBuilder<List<Result>>(
      stream: taskBloc.mainListBS.stream,
      initialData: null,
      builder: (context, snapshot) {
        if (snapshot.data == null) {
          taskBloc.getTaskList(dbCall: true, context: context);
          return Center(
            child: SizedBox(
              height: 40,
              width: 40,
              child: CircularProgressIndicator(),
            ),
          );
        } else if (snapshot.data!.isNotEmpty) {
          return ListView.builder(
            shrinkWrap: true,

            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              return Column(
                children: [
                  singleItem(snapshot.data![index], index),
                  if (index == snapshot.data!.length - 1)
                    SizedBox(height: Utils.getSize(60)),
                ],
              );
            },
            itemCount: snapshot.data!.length,
          );
        } else if (snapshot.data!.isEmpty) {
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              return Center(
                child: Container(
                  margin: EdgeInsets.only(top: Utils.getSize(16)),
                  child: CommonText(text: "NO Record Found"),
                ),
              );
            },
            itemCount: 1,
          );
        } else {
          return SizedBox(
            height: 50,
            width: 50,
            child: CircularProgressIndicator(),
          );
        }
      },
    );
  }

  singleItem(Result model, int index) {
    return InkWell(
      onTap: () async {
        deleteEditBottomSheet(context, model.id.toString());
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => TaskFormPage()),
        // );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: Utils.getSize(16)),
            decoration: BoxDecoration(
              color: ConstantColors.white,
              borderRadius: BorderRadius.circular(Utils.getSize(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(Utils.getSize(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          !Utils.checkString(model.id.toString())
                              ? CommonText(
                                  text: "Task :  ",
                                  fontWeight: FontWeight.bold,
                                )
                              : SizedBox(),
                          CommonText(text: " ${model.id.toString()}"),
                        ],
                      ),
                      SizedBox(height: Utils.getSize(16.0)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          !Utils.checkString(model.title.toString())
                              ? CommonText(
                                  text: "Title :   ",
                                  fontWeight: FontWeight.bold,
                                )
                              : SizedBox(),
                          Expanded(
                            child: CommonText(
                              text: Utils.getBlankIfNull(
                                model.title.toString(),
                              ),
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Utils.getSize(16.0)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: model.completed == true
                                  ? ConstantColors.red
                                  : ConstantColors.pendingColor,

                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: CommonText(
                              text: model.completed == true
                                  ? "Completed"
                                  : "Pending",
                              color: ConstantColors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: ConstantColors.black.withOpacity(0.1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void deleteEditBottomSheet(BuildContext context, String taskID) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(Utils.getSize(12)),
                      topRight: Radius.circular(Utils.getSize(12)),
                    ),
                    // color: ConstantColors.white,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(Utils.getSize(24.0)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            SizedBox(height: Utils.getSize(24)),
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(Utils.getSize(24.0)),
                                height:
                                    MediaQuery.of(context).size.height * 0.30,
                                decoration: BoxDecoration(
                                  color: ConstantColors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),

                                child: Column(
                                  children: [
                                    InkWell(
                                      onTap: () {},
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 1,
                                            child: Icon(Icons.add_chart),
                                          ),
                                          Expanded(
                                            flex: 4,
                                            child: CommonText(
                                              text: "Create Task",
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Divider(),
                                    ),
                                    InkWell(
                                      onTap: () {},
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 1,
                                            child: Icon(Icons.edit_document),
                                          ),
                                          Expanded(
                                            flex: 4,
                                            child: CommonText(
                                              text: "Update Task",
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Divider(),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Navigator.pop(context);
                                        deleteAsked(taskID);
                                      },
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 1,
                                            child: Icon(Icons.delete_forever),
                                          ),
                                          Expanded(
                                            flex: 4,
                                            child: CommonText(
                                              text: "Delete Task",
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Divider(),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: Utils.getSize(24)),
                            Container(
                              width: double.infinity,

                              child: CommonButton(
                                label: "Cancel",
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    ).whenComplete(() {
      setState(() {});
    });
  }

  deleteAsked(String taskID) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async {
          Utils.showToast("Close dialog first");

          return false;
        },
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: ConstantColors.white,
                borderRadius: BorderRadius.circular(16), // Rounded corners
                border: Border.all(
                  color: Colors.black, // Border color
                  width: 1, // Border width
                ),
              ),
              padding: EdgeInsets.all(Utils.getSize(14.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CommonText(
                    text: "Are you Sure",
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  SizedBox(height: Utils.getSize(10)),
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 50,
                    color: Colors.red,
                  ),
                  SizedBox(height: Utils.getSize(10)),
                  Wrap(children: [CommonText(text: "", fontSize: 14)]),
                  SizedBox(height: Utils.getSize(10)),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(Utils.getSize(16.0)),
                          child: CommonButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            label: "No",
                            buttonColor: ConstantColors.black,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(Utils.getSize(16.0)),
                          child: CommonButton(
                            label: "Yes",
                            onPressed: () async {
                              await taskBloc.deleteTask(taskID: taskID);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

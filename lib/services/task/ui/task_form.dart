import 'package:appscrip_task_management/services/task/bloc/task_bloc.dart';
import 'package:appscrip_task_management/services/task/model/task_list_model.dart';
import 'package:appscrip_task_management/view/components/common_button.dart';
import 'package:appscrip_task_management/view/components/common_text.dart';
import 'package:appscrip_task_management/view/components/common_textfield.dart';
import 'package:appscrip_task_management/view/utility/Utils.dart';
import 'package:appscrip_task_management/view/utility/dynamic_view.dart';
import 'package:flutter/material.dart';
import 'package:appscrip_task_management/services/task/ui/task_list_page.dart';
import 'package:intl/intl.dart';

import '../../../view/utility/constant_color.dart';

class TaskFormPage extends StatefulWidget {
  Result? model;
  bool update = false;

  TaskFormPage({this.model, required this.update, super.key});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  String? title;
  String? description;
  DateTime? dueDate;
  String? priority;
  String? status;
  String? assignedUser;

  TextEditingController titleCon = TextEditingController(),
      descriptionCon = TextEditingController();

  @override
  void initState() {
    super.initState();

    titleCon.text = Utils.getBlankIfNull(widget.model?.title.toString() ?? "");
  }

  // Replace with your user loading logic
  final List<String> userList = ["Alice", "Bob", "Charlie"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CommonText(
          text: "TaskForm",
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        backgroundColor: Colors.blue.shade100,
      ),
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Colors.blue.shade100, Colors.yellow.shade300],
            ),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                SizedBox(height: 20),

                CommonTextField(
                  isValidate: false,
                  headerLabel: "Title",
                  hintText: "Enter Title",
                  con: titleCon,
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Title required' : null,
                  onChanged: (value) => titleCon.text = value,
                ),
                SizedBox(height: 20),
                CommonTextField(
                  headerLabel: "Description",
                  isValidate: false,
                  hintText: "Description",
                  maxLine: 3,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Description required'
                      : null,
                  onChanged: (value) => description = value,
                ),
                SizedBox(height: 20),

                CommonTextField(
                  isValidate: false,
                  obscureText: false,
                  readOnly: true,
                  headerLabel: "Due Date",
                  hintText: dueDate == null
                      ? 'Pick Due Date'
                      : DateFormat('dd MMM yyyy').format(dueDate!),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,

                      initialDate: dueDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => dueDate = picked);
                  },

                  suffixIcon: Icon(Icons.calendar_today),
                ),
                SizedBox(height: 20),
                CommonText(text: "Priority"),
                SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: priority,
                  items: ['High', 'Medium', 'Low']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                  ),
                  validator: (value) =>
                      value == null ? 'Priority required' : null,
                  onChanged: (value) => setState(() => priority = value),
                ),
                SizedBox(height: 20),
                CommonText(text: "Status"),
                SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: status,
                  items: ['To-Do', 'In Progress', 'Done']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                  ),
                  validator: (value) =>
                      value == null ? 'Status required' : null,
                  onChanged: (value) => setState(() => status = value),
                ),
                SizedBox(height: 20),
                CommonText(text: "Assigned User"),
                SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: assignedUser,
                  items: userList
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ConstantColors.lightGreyBorderColor,
                      ),
                    ),
                  ),
                  validator: (value) =>
                      value == null ? 'Assigned user required' : null,
                  onChanged: (value) => setState(() => assignedUser = value),
                ),

                SizedBox(height: 30),
                CommonButton(
                  label: "widget.task" == null ? 'Create Task' : 'Update Task',
                  onPressed: () async {
                    if (_formKey.currentState?.validate() ?? false) {
                      _formKey.currentState!.save();
                      DynamicView.showProgress(
                        "Loading please wait..",
                        context,
                      );

                      widget.update
                          ? await TaskBloc().updateTask(
                              title: titleCon.text ?? "",
                              disc: description ?? "",
                              dueDate: dueDate.toString(),
                              priority: priority,
                              status: status,
                              assignTask: assignedUser,
                            )
                          : await TaskBloc().updateTask(
                              title: titleCon.text ?? "",
                              disc: description ?? "",
                              dueDate: dueDate.toString(),
                              priority: priority,
                              status: status,
                              assignTask: assignedUser,
                            );
                      DynamicView.dismissProgress();
                      Navigator.pop(context);
                    }
                  },
                ),

                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

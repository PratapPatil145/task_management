import 'package:flutter/material.dart';
import 'package:appscrip_task_management/services/task/ui/task_list_page.dart';

class TaskFormPage extends StatefulWidget {
  // final Task? task;

  const TaskFormPage({super.key});

  @override
  _TaskFormPageState createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  String? title;
  String? description;
  DateTime? dueDate;
  String? priority;
  String? status;
  String? assignedUser;

  @override
  void initState() {
    super.initState();
    // if (widget.task != null) {
    //   title = widget.task!.title;
    //   description = widget.task!.description;
    //   dueDate = widget.task!.dueDate;
    //   priority = widget.task!.priority;
    //   status = widget.task!.status;
    //   assignedUser = widget.task!.assignedUser;
    // }
  }

  // Replace with your user loading logic
  final List<String> userList = ["Alice", "Bob", "Charlie"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                SizedBox(height: 24),
                TextFormField(
                  initialValue: title,
                  decoration: InputDecoration(labelText: 'Title'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Title required' : null,
                  onSaved: (value) => title = value,
                ),
                TextFormField(
                  initialValue: description,
                  decoration: InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Description required'
                      : null,
                  onSaved: (value) => description = value,
                ),
                ListTile(
                  title: Text(
                    dueDate == null ? 'Pick Due Date' : '${dueDate!.toLocal()}',
                  ),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: dueDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => dueDate = picked);
                  },
                ),
                DropdownButtonFormField<String>(
                  value: priority,
                  items: ['High', 'Medium', 'Low']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  decoration: InputDecoration(labelText: 'Priority'),
                  validator: (value) =>
                      value == null ? 'Priority required' : null,
                  onChanged: (value) => setState(() => priority = value),
                ),
                DropdownButtonFormField<String>(
                  value: status,
                  items: ['To-Do', 'In Progress', 'Done']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  decoration: InputDecoration(labelText: 'Status'),
                  validator: (value) =>
                      value == null ? 'Status required' : null,
                  onChanged: (value) => setState(() => status = value),
                ),
                DropdownButtonFormField<String>(
                  value: assignedUser,
                  items: userList
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  decoration: InputDecoration(labelText: 'Assigned User'),
                  validator: (value) =>
                      value == null ? 'Assigned user required' : null,
                  onChanged: (value) => setState(() => assignedUser = value),
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      _formKey.currentState!.save();
                      // Save task to local storage or API
                    }
                  },
                  child: Text(
                    "widget.task" == null ? 'Create Task' : 'Update Task',
                  ),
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

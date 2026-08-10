import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:todo_list/data/data.dart';
import 'package:todo_list/data/repo/repository.dart';
import 'package:todo_list/main.dart';
import 'package:todo_list/screens/edit/cubit/edit_task_cubit.dart';
import 'package:todo_list/screens/edit/edit.dart';
import 'package:todo_list/screens/home/bloc/task_list_bloc.dart';
import 'package:todo_list/widgets.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final TextEditingController controller = TextEditingController();
  // final ValueNotifier<String> searchKeywordNotifier = ValueNotifier("");

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    return Scaffold(
      // appBar: AppBar(title: Text("To Do List")),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => BlocProvider<EditTaskCubit>(
                create: (BuildContext context) {
                  return EditTaskCubit(
                    TaskEntity(),
                    context.read<Repository<TaskEntity>>(),
                  );
                },
                child: EditTaskScreen(),
              ),
            ),
          );
        },
        label: Row(children: [Text("Add New Task"), Icon(CupertinoIcons.add)]),
      ),
      body: BlocProvider<TaskListBloc>(
        create: (context) =>
            TaskListBloc(context.read<Repository<TaskEntity>>()),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeData.colorScheme.primary,
                      themeData.colorScheme.primaryFixed,
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "To Do List",
                            style: themeData.textTheme.headlineSmall!.apply(
                              color: themeData.colorScheme.onPrimary,
                            ),
                          ),
                          Icon(
                            CupertinoIcons.share,
                            color: themeData.colorScheme.onPrimary,
                          ),
                        ],
                      ),

                      SizedBox(height: 14),

                      Container(
                        height: 38,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(19),
                          color: themeData.colorScheme.onPrimary,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                            ),
                          ],
                        ),

                        child: TextField(
                          onChanged: (value) {
                            context.read<TaskListBloc>().add(
                              TaskListSearch(value),
                            );
                          },
                          controller: controller,
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              color: Color(0xffAFBED0),
                            ),

                            hintText: "Search tasks...",
                            hintStyle: TextStyle(color: secondaryTextColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Consumer<Repository<TaskEntity>>(
                  builder:
                      (
                        BuildContext context,
                        Repository<TaskEntity> value,
                        Widget? child,
                      ) {
                        context.read<TaskListBloc>().add(TaskListStarted());
                        return BlocBuilder<TaskListBloc, TaskListState>(
                          builder: (context, state) {
                            if (state is TaskListSuccess) {
                              return TaskList(
                                items: state.items,
                                themeData: themeData,
                              );
                            } else if (state is TaskListEmpty) {
                              return EmptyState();
                            } else if (state is TaskListLoading ||
                                state is TaskListInitial) {
                              return Center(child: CircularProgressIndicator());
                            } else if (state is TaskListError) {
                              return Center(child: Text(state.errorMessage));
                            } else {
                              throw Exception('state is not valid...');
                            }
                          },
                        );
                      },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskList extends StatelessWidget {
  const TaskList({super.key, required this.items, required this.themeData});

  final List<TaskEntity> items;
  final ThemeData themeData;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today",
                    style: themeData.textTheme.headlineSmall!.apply(
                      fontSizeFactor: 0.9,
                    ),
                  ),
                  SizedBox(height: 4),
                  Container(
                    height: 3,
                    width: 70,
                    decoration: BoxDecoration(
                      color: themeData.colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              MaterialButton(
                elevation: 0,
                color: Color(0xffEAEFF5),
                textColor: secondaryTextColor,
                onPressed: () {
                  context.read<TaskListBloc>().add(TaskListDeleteAll());
                },
                child: Row(
                  children: [
                    Text("Delete All"),
                    SizedBox(width: 4),
                    Icon(CupertinoIcons.trash, size: 18),
                  ],
                ),
              ),
            ],
          );
        } else {
          final TaskEntity task = items[index - 1];
          return TaskItem(task: task);
        }
      },
    );
  }
}

class TaskItem extends StatefulWidget {
  const TaskItem({super.key, required this.task});

  final TaskEntity task;

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> {
  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final Color priorityColor;
    switch (widget.task.priority) {
      case Priority.low:
        priorityColor = lowPriority;

        break;

      case Priority.normal:
        priorityColor = normalPriority;
        break;

      case Priority.high:
        priorityColor = highPriority;
        break;
    }

    const double height = 74;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BlocProvider<EditTaskCubit>(
              create: (context) => EditTaskCubit(widget.task, context.read<Repository<TaskEntity>>()),
              child: EditTaskScreen(),
            ),
          ),
        );
      },
      onLongPress: () async {
        final taskRepository = Provider.of<Repository<TaskEntity>>(
          context,
          listen: false,
        );
        await taskRepository.delete(widget.task);
      },

      child: Container(
        padding: EdgeInsets.only(left: 16),
        height: height,
        margin: EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          color: themeData.colorScheme.surface,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
          ],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            MyCheckBox(
              value: widget.task.isCompleted,
              onTap: () {
                setState(() {
                  widget.task.isCompleted = !widget.task.isCompleted;
                });
              },
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                widget.task.name,
                style: TextStyle(
                  fontSize: 14,
                  decoration: widget.task.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),

            SizedBox(width: 8),

            Container(
              width: 5,
              height: height,
              decoration: BoxDecoration(
                color: priorityColor,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

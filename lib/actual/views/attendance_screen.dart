import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_logs_response.dart';
import '../models/attendance_response.dart';
import '../viewmodel/attendance_log_viewmodel.dart';
import '../viewmodel/attendance_mark_viewmodel.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  @override
  void initState() {
    super.initState();
    // Load attendance logs on screen load
    Future.microtask(
      () => ref.read(attendanceLogProvider.notifier).fetchAttendanceLogs(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logsState = ref.watch(attendanceLogProvider);
    final markState = ref.watch(attendanceMarkProvider);
    final markVM = ref.read(attendanceMarkProvider.notifier);
    final logsVM = ref.read(attendanceLogProvider.notifier);

    // Listen for attendance mark result (snackbars + refresh)
    ref.listen(attendanceMarkProvider, (prev, next) {
      next.when(
        data: (attendance) {
          if (attendance == null) return;
          if (attendance.success) {
            /*ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(attendance.message),
              backgroundColor: Colors.green,
            ));*/
            final snackBar = SnackBar(
              content: Text(attendance.message),
              backgroundColor: Colors.green,
              // Set a longer duration so the user has time to press 'OK'
              duration: const Duration(seconds: 10),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {                  // Dismiss snackbar
                },
              ),
            );
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
            logsVM.fetchAttendanceLogs();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(attendance.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        error: (err, _) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$err'),
            backgroundColor: Colors.red,
          ),
        ),
        loading: () {},
      );
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(''),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Stack(
        children: [
          // Always build the page shell. Inside we will display list or "no data" inside list area.
          logsState.when(
            data: (logsModel) {
              final userName = logsModel?.user.fullName ?? 'User';
              final attendanceList = logsModel?.attendanceLogs ?? [];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      "Welcome $userName!",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Image.asset('assets/logo.png', height: 100),
                    const SizedBox(height: 12),
                    Text(
                      "Navodaya Bank Attendance",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Table Header
                    _buildHeader(),

                    // The list area: shows items or an inline "no data" message
                    _buildAttendanceList(attendanceList),

                    const SizedBox(height: 16),

                    // Buttons (IN / OUT) — markVM handles marking
                    _buildActionButtons(markVM, markState.isLoading),

                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
            loading: () {
              // Show scaffold shell with a placeholder list area containing a loading indicator
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      "Welcome!",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Image.asset('assets/logo.png', height: 100),
                    const SizedBox(height: 16),
                    _buildHeader(),
                    // show a small loader inside the list area while fetching
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            CircularProgressIndicator(),
                            SizedBox(height: 8),
                            Text('Loading attendance...'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildActionButtons(markVM, markState.isLoading),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
            error: (err, _) {
              // Show shell but with an inline error in the list area (so rest remains visible)
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      "Welcome!",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Image.asset('assets/logo.png', height: 100),
                    const SizedBox(height: 16),
                    _buildHeader(),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Failed to load attendance: $err',
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildActionButtons(markVM, markState.isLoading),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),

          // Global overlay while marking attendance
          if (markState.isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // Header Row
  Widget _buildHeader() {
    const headerStyle = TextStyle(fontWeight: FontWeight.bold);
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.teal.shade50,
      child: const Row(
        children: [
          Expanded(flex: 1, child: Text('S.No', style: headerStyle)),
          Expanded(flex: 3, child: Text('Date', style: headerStyle)),
          Expanded(flex: 2, child: Text('Time', style: headerStyle)),
          Expanded(flex: 3, child: Text('Branch', style: headerStyle)),
          Expanded(flex: 2, child: Text('Type', style: headerStyle)),
        ],
      ),
    );
  }

  // Attendance List - shows items OR an inline "no data" message without replacing entire screen
  Widget _buildAttendanceList(List<AttendanceLog> logs) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(4),
        ),
        child: logs.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "No attendance data available",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                ),
              )
            : ListView.separated(
                itemCount: logs.length,
                separatorBuilder: (_, __) =>
                    Divider(color: Colors.grey.shade200, height: 1),
                itemBuilder: (context, index) {
                  final item = logs[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(flex: 1, child: Text('${index + 1}')),
                        Expanded(flex: 3, child: Text(item.logDate)),
                        Expanded(flex: 2, child: Text(item.logTime)),
                        Expanded(flex: 3, child: Text(item.branchName)),
                        Expanded(
                          flex: 2,
                          child: Text(
                            item.punchType.toUpperCase(),
                            style: TextStyle(
                              color: item.punchType == 'in'
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  // IN / OUT Buttons
  Widget _buildActionButtons(
      AttendanceMarkViewModel viewModel, bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (viewModel.showInButton)
          ElevatedButton(
            onPressed: viewModel.canPressIn
                ? () => ref
                    .read(attendanceMarkProvider.notifier)
                    .markAttendance('in')
                : null,
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(350, 50),
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('IN'),
                const SizedBox(width: 8),
              ],
            ),
          ),
        if (viewModel.showOutButton)
          ElevatedButton(
            onPressed: viewModel.canPressOut
                ? null // Disable button if loading or not allowed
                : () => viewModel.markAttendance('out'),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red,
              minimumSize: const Size(350, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0)),
            ),
            child: const Text('OUT'),
          ),
      ],
    );
  }
}

// ignore_for_file: file_names

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'nativeClass.dart';

class AppInfoScreen extends StatefulWidget {
  final String appName;
  final String isSystemApp;
  final String version;
  final String versionCode;
  final String packageName;

  const AppInfoScreen({
    super.key,
    required this.appName,
    required this.isSystemApp,
    required this.version,
    required this.versionCode,
    required this.packageName,
  });

  @override
  State<AppInfoScreen> createState() => _AppInfoScreenState();
}

class _AppInfoScreenState extends State<AppInfoScreen> {
  bool isOpen = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.appName),
        backgroundColor: Colors.black.withOpacity(.1),
        surfaceTintColor: Colors.transparent,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: AppInfoService.getAppAdditionalInfo(widget.packageName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text('Failed to load app info'));
          } else {
            final appInfo = snapshot.data!;

            final permissions = appInfo['permissions'] as List<dynamic>? ?? [];

            return SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.all(0),
                              title: Text(widget.isSystemApp),
                            ),
                            ListTile(
                              contentPadding: const EdgeInsets.all(0),
                              title: const Text(
                                'Version',
                              ),
                              subtitle: Text(
                                widget.version,
                              ),
                            ),
                            ListTile(
                              contentPadding: const EdgeInsets.all(0),
                              title: const Text(
                                'Version Code',
                              ),
                              subtitle: Text(
                                widget.versionCode,
                              ),
                            ),
                            ListTile(
                              contentPadding: const EdgeInsets.all(0),
                              title: const Text(
                                'Package Name',
                              ),
                              subtitle: Text(
                                widget.packageName,
                              ),
                            ),
                          ],
                        ),
                        ...appInfo.entries
                            .where((entry) => entry.key != 'permissions')
                            .map((entry) {
                          return ListTile(
                            contentPadding: const EdgeInsets.all(0),
                            title: Text(entry.key),
                            subtitle: Text(entry.value.toString()),
                          );
                        }),
                        const Divider(),
                        ListTile(
                          contentPadding: const EdgeInsets.all(0),
                          onTap: () {
                            isOpen = !isOpen;
                            setState(() {});
                          },
                          title: const Text('Permissions'),
                          subtitle: const Text(
                              'Permissions declared in manifest file:'),
                          trailing: Icon(
                            isOpen == false
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    child: isOpen == false
                        ? const SizedBox.shrink()
                        : Container(
                            color: Colors.black,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Menifest Permissions',
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 99, 169, 235),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    decoration: TextDecoration.underline,
                                    decorationColor:
                                        Color.fromARGB(255, 99, 169, 235),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                ...permissions.map(
                                  (permission) => SizedBox(
                                    width: double.infinity,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          CupertinoIcons.arrow_turn_down_right,
                                          size: 10,
                                          color:
                                              Color.fromARGB(255, 168, 138, 49),
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            '<$permission>',
                                            style: const TextStyle(
                                              color: Color.fromARGB(
                                                  255, 166, 66, 59),
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

// ignore_for_file: use_build_context_synchronously, library_private_types_in_public_api, file_names

import 'package:device_installed_apps/app_info.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:device_installed_apps/device_installed_apps.dart';
import 'package:installed_apps_detail/appInfoView.dart';
import 'package:flutter/services.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const platform = MethodChannel('app_info_channel');

  List<AppInfo> systemApps = [];
  List<AppInfo> nonSystemApps = [];

  int selectedIndex = 0;
  final pageController = PageController();

  @override
  void initState() {
    super.initState();
    fetchInstalledApps();
  }

  Future<void> fetchInstalledApps() async {
    List<AppInfo> apps = await DeviceInstalledApps.getApps(
      includeSystemApps: true,
      includeIcon: true,
      permissions: [],
      shouldHasAllPermissions: false,
    );
    for (var i = 0; i < apps.length; i++) {
      bool isSystemApp =
          await DeviceInstalledApps.isSystemApp(apps[i].bundleId!.toString()) ??
              false;

      if (isSystemApp) {
        systemApps.add(apps[i]);
      } else {
        nonSystemApps.add(apps[i]);
      }
    }

    setState(() {});
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Installed Apps'),
        backgroundColor: Colors.black.withOpacity(.1),
        surfaceTintColor: Colors.black.withOpacity(.1),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(8.0),
            child: Text(
              selectedIndex == 0
                  ? 'User Apps: ${nonSystemApps.length}'
                  : 'System Apps: ${systemApps.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: PageView(
              controller: pageController,
              onPageChanged: (value) {
                selectedIndex = value;
                setState(() {});
              },
              children: [
                buildAppList(nonSystemApps),
                buildAppList(systemApps),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedLabelStyle: const TextStyle(color: Colors.black),
        unselectedLabelStyle: const TextStyle(color: Colors.black),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        currentIndex: selectedIndex,
        onTap: (value) {
          pageController.jumpToPage(value);
          setState(() {});
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.apps,
              color: selectedIndex == 0
                  ? Colors.black
                  : Colors.black.withOpacity(.3),
            ),
            label: 'User Apps',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.system_update,
              color: selectedIndex == 1
                  ? Colors.black
                  : Colors.black.withOpacity(.3),
            ),
            label: 'System Apps',
          ),
        ],
      ),
    );
  }

  Widget buildAppList(List<AppInfo> apps) {
    if (apps.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    bool isUserApps = apps == nonSystemApps;

    return ListView.builder(
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];

        return Padding(
          padding: EdgeInsets.only(left: 15, right: isUserApps ? 0 : 15),
          child: ListTile(
            contentPadding: const EdgeInsets.all(0),
            leading: app.icon != null
                ? Image.memory(app.icon!, width: 40, height: 40)
                : const Icon(Icons.apps, size: 40),
            title: Text(app.name!),
            subtitle: Text(app.bundleId.toString()),
            trailing: isUserApps
                ? SizedBox(
                    width: 100,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            size: 20,
                            color: Colors.black,
                          ),
                          onPressed: () async {
                            try {
                              await DeviceInstalledApps.launchApp(
                                  app.bundleId!);
                            } catch (e) {
                              debugPrint("Error launching app: $e");
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            CupertinoIcons.delete_solid,
                            size: 20,
                            color: Colors.black,
                          ),
                          onPressed: () async {
                            try {
                              await platform.invokeMethod(
                                  'uninstallApp', app.bundleId);
                            } catch (e) {
                              debugPrint("Error uninstalling app: $e");
                            }
                          },
                        ),
                      ],
                    ),
                  )
                : null,
            onTap: () async {
              bool isSystemApp =
                  await DeviceInstalledApps.isSystemApp(app.bundleId!) ?? false;

              String systemApp =
                  '${app.name} is ${isSystemApp ? "a system app" : "not a system app"}';

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AppInfoScreen(
                    appName: app.name.toString(),
                    isSystemApp: systemApp,
                    version: app.versionName.toString(),
                    versionCode: app.versionCode.toString(),
                    packageName: app.bundleId.toString(),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

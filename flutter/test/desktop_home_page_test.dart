import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class _HomeBinding extends Fake implements RustdeskImpl {
  @override
  bool isIncomingOnly({dynamic hint}) => false;
  @override
  bool isOutgoingOnly({dynamic hint}) => false;
  @override
  bool isCustomClient({dynamic hint}) => false;
  @override
  bool isDisableSettings({dynamic hint}) => false;
  @override
  bool isDisableInstallation({dynamic hint}) => false;
  @override
  bool isDisableAb({dynamic hint}) => true;
  @override
  bool isDisableGroupPanel({dynamic hint}) => true;
  @override
  bool mainIsOptionFixed({required String key, dynamic hint}) => false;
  @override
  bool mainIsInstalled({dynamic hint}) => true;
  @override
  bool mainIsInstalledDaemon({required bool prompt, dynamic hint}) => true;
  @override
  bool mainIsInstalledLowerVersion({dynamic hint}) => false;
  @override
  bool mainIsCanScreenRecording({required bool prompt, dynamic hint}) => false;
  @override
  bool mainIsProcessTrusted({required bool prompt, dynamic hint}) => true;
  @override
  bool mainIsCanInputMonitoring({required bool prompt, dynamic hint}) => true;
  @override
  Future<bool> isPresetPassword({dynamic hint}) async => false;
  @override
  String translate(
      {required String name, required String locale, dynamic hint}) {
    const zh = {
      'Your Desktop': '你的桌面',
      'Control Remote Desktop': '控制远程桌面',
      'desk_tip': '你的桌面可以通过下面的 ID 和密码访问。',
      'One-time Password': '一次性密码',
      'Permissions': '权限',
      'config_screen': '为了能够远程访问你的桌面，请给予 RustDesk "屏幕录制" 权限。',
      'Configure': '配置',
      'Help': '帮助',
      'Connect': '连接',
      'Enter Remote ID': '输入对方 ID',
      'Ready': '就绪',
    };
    return zh[name] ?? name;
  }

  @override
  String mainGetLocalOption({required String key, dynamic hint}) => '';
  @override
  String getLocalFlutterOption({required String k, dynamic hint}) =>
      k == kOptionPeerTabVisible ? '[true,true,true,false,false]' : '';
  @override
  Future<void> setLocalFlutterOption(
      {required String k, required String v, dynamic hint}) async {}
  @override
  String mainGetBuildinOption({required String key, dynamic hint}) => '';
  @override
  String mainGetOptionSync({required String key, dynamic hint}) => '';
  @override
  Future<String> mainGetOption({required String key, dynamic hint}) async => '';
  @override
  String mainUriPrefixSync({dynamic hint}) => 'rustdesk';
  @override
  Future<String> mainGetError({dynamic hint}) async => '';
  @override
  Future<String> mainGetMyId({dynamic hint}) async => '78640729';
  @override
  Future<String> mainGetConnectStatus({dynamic hint}) async =>
      '{"status_num":1,"video_conn_count":0}';
  @override
  Future<bool> mainIsUsingPublicServer({dynamic hint}) async => false;
  @override
  Future<String> mainGetLastRemoteId({dynamic hint}) async => '';
  @override
  Future<void> mainLoadRecentPeers({dynamic hint}) async {}
  @override
  Future<void> mainLoadLanPeers({dynamic hint}) async {}
  @override
  Future<String> mainGetCommon({required String key, dynamic hint}) async => '';
  @override
  String mainGetCommonSync({required String key, dynamic hint}) => '';
}

void main() {
  setUpAll(() async {
    isTest = true;
    platformFFI.setBindingForTesting(_HomeBinding());
    await initGlobalFFI();
  });

  testWidgets(
      'default home window shows ID, password, permission and connect without scrolling',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'), (call) async => null);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('uni_links/messages'), (call) async => null);

    gFFI.serverModel.serverId.text = '78 640 729';
    gFFI.serverModel.serverPasswd.text = 'bg4vpg';

    await tester.pumpWidget(GetMaterialApp(
      theme: MyTheme.lightTheme,
      home: ChangeNotifierProvider.value(
        value: gFFI.peerTabModel,
        child: const Scaffold(
          body: Row(
            children: [
              SizedBox(width: 88),
              Expanded(child: DesktopHomePage()),
            ],
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    Rect rectOf(Finder finder) {
      final box = tester.renderObject<RenderBox>(finder.first);
      return box.localToGlobal(Offset.zero) & box.size;
    }

    void expectFullyVisible(Finder finder, String label) {
      expect(finder, findsWidgets, reason: '$label missing');
      final rect = rectOf(finder);
      expect(rect.top, greaterThanOrEqualTo(0), reason: '$label clipped top');
      expect(rect.bottom, lessThanOrEqualTo(600),
          reason: '$label clipped bottom');
      expect(rect.height, greaterThan(0), reason: '$label has no height');
    }

    expectFullyVisible(find.text('ID'), 'ID label');
    expectFullyVisible(find.text('78 640 729'), 'local ID');
    expect(rectOf(find.text('78 640 729')).height, greaterThanOrEqualTo(28));
    expectFullyVisible(find.text('一次性密码'), 'one-time password label');
    expectFullyVisible(find.text('bg4vpg'), 'one-time password');
    expectFullyVisible(find.text('权限'), 'permission title');
    expectFullyVisible(find.text('配置'), 'permission configure');
    expectFullyVisible(find.text('帮助'), 'permission help');
    expectFullyVisible(find.text('连接'), 'connect');

    for (final el in find.byType(Scrollable).evaluate()) {
      final state = (el as StatefulElement).state as ScrollableState;
      if (state.widget.axis == Axis.vertical) {
        expect(state.position.maxScrollExtent, 0,
            reason: 'home window should not need to scroll');
      }
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

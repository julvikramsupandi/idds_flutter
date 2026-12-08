import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idds_flutter/idds_flutter.dart';

import 'test_app.dart';

void main() {
  group('IddsChipGroup', () {
    const List<IddsChipOption<String>> options = <IddsChipOption<String>>[
      IddsChipOption<String>(value: 'a', label: 'Satu'),
      IddsChipOption<String>(value: 'b', label: 'Dua'),
      IddsChipOption<String>(value: 'c', label: 'Tiga', enabled: false),
    ];

    testWidgets('satu pilihan: memilih dan membatalkan',
        (WidgetTester tester) async {
      Set<String>? result;
      await tester.pumpWidget(
        testApp(IddsChipGroup<String>(
            options: options,
            selected: const <String>{'a'},
            onChanged: (Set<String> v) => result = v)),
      );
      await tester.tap(find.text('Dua'));
      expect(result, <String>{'b'});
      await tester.tap(find.text('Satu'));
      expect(result, isEmpty);
    });

    testWidgets('banyak pilihan menambah ke himpunan',
        (WidgetTester tester) async {
      Set<String>? result;
      await tester.pumpWidget(
        testApp(
          IddsChipGroup<String>(
            options: options,
            multiple: true,
            selected: const <String>{'a'},
            onChanged: (Set<String> v) => result = v,
          ),
        ),
      );
      await tester.tap(find.text('Dua'));
      expect(result, <String>{'a', 'b'});
    });

    testWidgets('pilihan nonaktif diabaikan', (WidgetTester tester) async {
      Set<String>? result;
      await tester.pumpWidget(
        testApp(IddsChipGroup<String>(
            options: options,
            selected: const <String>{},
            onChanged: (Set<String> v) => result = v)),
      );
      await tester.tap(find.text('Tiga'), warnIfMissed: false);
      expect(result, isNull);
    });

    testWidgets('chip selebar isinya, tinggi sesuai ukuran',
        (WidgetTester tester) async {
      await tester.pumpWidget(testApp(
          IddsChip(label: const Text('A'), selected: false, onPressed: () {})));
      final Size size = tester.getSize(find.byType(IddsChip));
      expect(size.height, 32);
      expect(size.width, lessThan(100));
    });
  });

  testWidgets('IddsTabMenu horizontal: area sentuh 48 dp di luar tab',
      (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      testApp(
        SizedBox(
          width: 360,
          height: 48,
          child: Center(
            child: IddsTabMenu<String>(
              fullWidth: true,
              value: 'masuk',
              onChanged: (String v) => result = v,
              items: const <IddsTabItem<String>>[
                IddsTabItem<String>(value: 'masuk', label: Text('Masuk')),
                IddsTabItem<String>(value: 'terkirim', label: Text('Terkirim')),
              ],
            ),
          ),
        ),
      ),
    );
    final Rect menu = tester.getRect(find.byType(IddsTabMenu<String>));
    expect(menu.height, lessThan(48));
    final double x = tester.getCenter(find.text('Terkirim')).dx;
    await tester.tapAt(Offset(x, menu.bottom + 2));
    expect(result, 'terkirim');
  });

  group('IddsButtonGroup', () {
    testWidgets('memilih segmen', (WidgetTester tester) async {
      int? result;
      await tester.pumpWidget(
        testApp(
          IddsButtonGroup<int>(
            value: 1,
            onChanged: (int v) => result = v,
            options: const <IddsButtonGroupOption<int>>[
              IddsButtonGroupOption<int>(value: 1, label: Text('Harian')),
              IddsButtonGroupOption<int>(value: 2, label: Text('Bulanan')),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Bulanan'));
      expect(result, 2);
    });

    testWidgets('expanded: selebar induk, segmen sama lebar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 300,
            child: IddsButtonGroup<int>(
              expanded: true,
              value: 1,
              onChanged: (_) {},
              options: const <IddsButtonGroupOption<int>>[
                IddsButtonGroupOption<int>(value: 1, label: Text('Masuk')),
                IddsButtonGroupOption<int>(value: 2, label: Text('Terkirim')),
                IddsButtonGroupOption<int>(value: 3, label: Text('Sampah')),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(IddsButtonGroup<int>)).width, 300);
      final double masuk = tester.getCenter(find.text('Masuk')).dx;
      final double terkirim = tester.getCenter(find.text('Terkirim')).dx;
      final double sampah = tester.getCenter(find.text('Sampah')).dx;
      expect(terkirim - masuk, closeTo(sampah - terkirim, 1));
    });

    testWidgets('area sentuh 48 dp: ketukan tepat di atas grup tetap memilih',
        (WidgetTester tester) async {
      int? result;
      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 48,
            child: Center(
              child: IddsButtonGroup<int>(
                value: 1,
                onChanged: (int v) => result = v,
                options: const <IddsButtonGroupOption<int>>[
                  IddsButtonGroupOption<int>(value: 1, label: Text('Harian')),
                  IddsButtonGroupOption<int>(value: 2, label: Text('Bulanan')),
                ],
              ),
            ),
          ),
        ),
      );
      final Rect group = tester.getRect(find.byType(IddsButtonGroup<int>));
      expect(group.height, lessThan(48));
      final double x = tester.getCenter(find.text('Bulanan')).dx;
      // Di luar grup, masih di dalam area 48 dp (grup 42 = +3 atas/bawah).
      await tester.tapAt(Offset(x, group.top - 2));
      expect(result, 2);
    });
  });

  group('IddsBreadcrumb', () {
    testWidgets('langkah sebelumnya bisa ditekan, langkah terakhir tidak',
        (WidgetTester tester) async {
      int home = 0;
      int last = 0;
      await tester.pumpWidget(
        testApp(
          IddsBreadcrumb(
            maxLength: 5,
            items: <IddsBreadcrumbItem>[
              IddsBreadcrumbItem(label: 'Beranda', onTap: () => home++),
              IddsBreadcrumbItem(
                  label: 'Beasiswa Gorontalo', onTap: () => last++),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Beranda'));
      expect(home, 1);
      expect(find.text('Beasi...'), findsOneWidget);
      await tester.tap(find.text('Beasi...'));
      expect(last, 0);
    });
  });

  group('IddsTabMenu', () {
    const List<IddsTabItem<String>> items = <IddsTabItem<String>>[
      IddsTabItem<String>(value: 'a', label: Text('Profil')),
      IddsTabItem<String>(value: 'b', label: Text('Dokumen')),
      IddsTabItem<String>(value: 'c', label: Text('Arsip'), enabled: false),
    ];

    for (final Axis direction in Axis.values) {
      for (final IddsTabVariant variant in IddsTabVariant.values) {
        testWidgets('${direction.name} ${variant.name}: memilih tab',
            (WidgetTester tester) async {
          String? result;
          await tester.pumpWidget(
            testApp(
              IddsTabMenu<String>(
                items: items,
                value: 'a',
                direction: direction,
                variant: variant,
                onChanged: (String v) => result = v,
              ),
            ),
          );
          await tester.tap(find.text('Dokumen'));
          expect(result, 'b');
          await tester.tap(find.text('Arsip'), warnIfMissed: false);
          expect(result, 'b');
        });
      }
    }

    testWidgets('fullWidth membagi rata lebar', (WidgetTester tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 600,
            child: IddsTabMenu<String>(
                items: items, value: 'a', fullWidth: true, onChanged: (_) {}),
          ),
        ),
      );
      expect(tester.getSize(find.byType(IddsTabMenu<String>)).width, 600);
    });

    testWidgets('tab yang tidak muat bisa digeser, tidak meluap',
        (WidgetTester tester) async {
      String? result;
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 200,
            child: IddsTabMenu<String>(
              items: const <IddsTabItem<String>>[
                IddsTabItem<String>(value: 'a', label: Text('Profil')),
                IddsTabItem<String>(value: 'b', label: Text('Dokumen')),
                IddsTabItem<String>(value: 'c', label: Text('Riwayat')),
                IddsTabItem<String>(value: 'd', label: Text('Pengaturan')),
              ],
              value: 'a',
              onChanged: (String v) => result = v,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(IddsTabMenu<String>)).width, 200);

      await tester.drag(find.text('Dokumen'), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pengaturan'));
      expect(result, 'd');
    });

    testWidgets('tab terpilih dari luar menu digeser ke dalam layar',
        (WidgetTester tester) async {
      const List<IddsTabItem<String>> many = <IddsTabItem<String>>[
        IddsTabItem<String>(value: 'a', label: Text('Profil')),
        IddsTabItem<String>(value: 'b', label: Text('Dokumen')),
        IddsTabItem<String>(value: 'c', label: Text('Riwayat')),
        IddsTabItem<String>(value: 'd', label: Text('Pengaturan')),
      ];
      Widget menu(String value) => testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                child: IddsTabMenu<String>(
                    items: many, value: value, onChanged: (_) {}),
              ),
            ),
          );
      await tester.pumpWidget(menu('a'));
      expect(tester.getRect(find.text('Pengaturan')).left, greaterThan(200));

      await tester.pumpWidget(menu('d'));
      await tester.pumpAndSettle();
      final Rect rect = tester.getRect(find.text('Pengaturan'));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(200));
    });

    testWidgets('di dalam Row (lebar tak terbatas) tetap selebar isinya',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        testApp(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              IddsTabMenu<String>(items: items, value: 'a', onChanged: (_) {}),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Dokumen'), findsOneWidget);
    });
  });

  group('IddsStepper', () {
    const List<IddsStep> steps = <IddsStep>[
      IddsStep(label: 'Data diri'),
      IddsStep(label: 'Dokumen'),
      IddsStep(label: 'Konfirmasi'),
    ];

    testWidgets('langkah selesai menampilkan centang, sisanya nomor',
        (WidgetTester tester) async {
      await tester.pumpWidget(testApp(const SizedBox(
          width: 600, child: IddsStepper(steps: steps, currentStep: 1))));
      expect(find.byType(IddsIcon), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('vertikal dengan content: linimasa, garis ikut tinggi isi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 360,
            child: IddsStepper(
              direction: Axis.vertical,
              steps: <IddsStep>[
                IddsStep(
                  label: 'Tahap 1',
                  status: IddsStepStatus.completed,
                  content: SizedBox(height: 120, child: Text('Isi panjang')),
                ),
                IddsStep(
                  label: 'Tahap 2',
                  status: IddsStepStatus.active,
                  highlighted: true,
                  content: Text('Isi pendek'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Isi panjang'), findsOneWidget);
      expect(find.text('Isi pendek'), findsOneWidget);
      expect(find.text('Tahap 1'), findsOneWidget);
      // Garis penghubung tahap 1 setidaknya setinggi isinya dikurangi kotak.
      final Iterable<Size> lines = tester
          .widgetList<Container>(find.byType(Container))
          .where((Container c) => c.constraints?.maxWidth == 2)
          .map((Container c) => tester.getSize(find.byWidget(c)));
      expect(lines, isNotEmpty);
      expect(lines.first.height, greaterThan(80));
    });

    testWidgets('onStepTap mengirim indeks', (WidgetTester tester) async {
      int? tapped;
      await tester.pumpWidget(
        testApp(
          IddsStepper(
            steps: steps,
            currentStep: 0,
            direction: Axis.vertical,
            onStepTap: (int i) => tapped = i,
          ),
        ),
      );
      await tester.tap(find.text('Konfirmasi'));
      expect(tapped, 2);
    });

    test('visibleIndexes meringkas di sekitar langkah fokus', () {
      expect(IddsStepper.visibleIndexes(5, 2, 7), <int?>[0, 1, 2, 3, 4]);
      expect(
        IddsStepper.visibleIndexes(8, 5, 7),
        <int?>[0, null, 3, 4, 5, 6, 7],
      );
      expect(
        IddsStepper.visibleIndexes(10, 1, 7),
        <int?>[0, 1, 2, 3, 4, null, 9],
      );
      expect(
        IddsStepper.visibleIndexes(12, 5, 7),
        <int?>[0, null, 4, 5, 6, null, 11],
      );
      for (int count = 8; count <= 15; count++) {
        for (int focus = 0; focus < count; focus++) {
          final List<int?> v = IddsStepper.visibleIndexes(count, focus, 7);
          expect(v.length, 7, reason: 'count $count focus $focus');
          expect(v, contains(focus), reason: 'count $count focus $focus');
        }
      }
    });

    testWidgets('dense: status per langkah, tanpa label, muat di 320px',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 320,
            child: IddsStepper(
              dense: true,
              maxVisible: 7,
              semanticLabel: 'Tahap 3 dari 9, menunggu tahap 2',
              steps: <IddsStep>[
                const IddsStep(
                  label: 'Paraf',
                  status: IddsStepStatus.completed,
                ),
                const IddsStep(status: IddsStepStatus.active),
                const IddsStep(
                  status: IddsStepStatus.upcoming,
                  highlighted: true,
                ),
                for (int i = 0; i < 6; i++)
                  const IddsStep(status: IddsStepStatus.upcoming),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      // Label tidak tampil pada mode ringkas.
      expect(find.text('Paraf'), findsNothing);
      expect(find.byType(IddsIcon), findsOneWidget);
      expect(find.text('…'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Tahap 3 dari 9, menunggu tahap 2'),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(IddsStepper)).height, lessThan(40));
    });

    testWidgets('cincin highlighted padat 2px dengan celah, tanpa bayangan',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 320,
            child: IddsStepper(
              dense: true,
              steps: <IddsStep>[
                IddsStep(status: IddsStepStatus.completed),
                IddsStep(status: IddsStepStatus.active, highlighted: true),
                IddsStep(status: IddsStepStatus.upcoming),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(IddsStepper)).height, 32);
      final Iterable<BoxDecoration> decorations = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((DecoratedBox d) => d.decoration)
          .whereType<BoxDecoration>();
      expect(
        decorations.any((BoxDecoration d) => d.boxShadow != null),
        isFalse,
      );
      expect(
        decorations.where((BoxDecoration d) => d.border?.top.width == 2),
        hasLength(1),
      );
    });
  });

  group('IddsPagination', () {
    test('nomor halaman yang tampil', () {
      expect(IddsPagination.visiblePages(1, 10), <int>[1, 2, 3]);
      expect(IddsPagination.visiblePages(5, 10), <int>[4, 5, 6]);
      expect(IddsPagination.visiblePages(10, 10), <int>[8, 9, 10]);
      expect(IddsPagination.visiblePages(1, 2), <int>[1, 2]);
    });

    testWidgets('tombol navigasi', (WidgetTester tester) async {
      int? page;
      await tester.pumpWidget(
        testApp(IddsPagination(
            currentPage: 5,
            totalPages: 10,
            onPageChanged: (int p) => page = p)),
      );
      await tester.tap(find.bySemanticsLabel('Halaman berikutnya'));
      expect(page, 6);
      await tester.tap(find.bySemanticsLabel('Halaman terakhir'));
      expect(page, 10);
      await tester.tap(find.bySemanticsLabel('Halaman 4'));
      expect(page, 4);
    });

    testWidgets('mengisi nomor halaman lalu Enter',
        (WidgetTester tester) async {
      int? page;
      await tester.pumpWidget(
        testApp(IddsPagination(
            currentPage: 1,
            totalPages: 10,
            onPageChanged: (int p) => page = p)),
      );
      await tester.enterText(find.byType(EditableText), '99');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(page, 10);
    });

    testWidgets('totalPages 0 tidak menampilkan apa-apa',
        (WidgetTester tester) async {
      await tester.pumpWidget(testApp(IddsPagination(
          currentPage: 1, totalPages: 0, onPageChanged: (_) {})));
      expect(find.text('Halaman'), findsNothing);
    });
  });

  group('IddsChipGroup kustomisasi', () {
    const List<IddsChipOption<int>> dayOptions = <IddsChipOption<int>>[
      IddsChipOption<int>(value: 7, label: '7 hari'),
      IddsChipOption<int>(value: 30, label: '30 hari'),
    ];

    testWidgets('mengisi nilai kustom lalu Enter', (WidgetTester tester) async {
      Set<int>? result;
      await tester.pumpWidget(testApp(
        SizedBox(
          width: 600,
          child: IddsChipGroup<int>(
            options: dayOptions,
            selected: const <int>{7},
            onChanged: (Set<int> v) => result = v,
            customization: IddsChipCustomization.integer(suffix: 'hari'),
          ),
        ),
      ));
      expect(find.byType(EditableText), findsNothing);
      await tester.tap(find.text('Kustomisasi'));
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);

      await tester.enterText(find.byType(EditableText), '45');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result, <int>{45});
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('nilai kustom tampil di label dan dipakai sebagai isian awal',
        (WidgetTester tester) async {
      await tester.pumpWidget(testApp(
        SizedBox(
          width: 600,
          child: IddsChipGroup<int>(
            options: dayOptions,
            selected: const <int>{45},
            onChanged: (_) {},
            customization: IddsChipCustomization.integer(suffix: 'hari'),
          ),
        ),
      ));
      expect(find.text('Kustomisasi: 45 hari'), findsOneWidget);
      await tester.tap(find.text('Kustomisasi: 45 hari'));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          '45');
    });

    testWidgets(
        'banyak pilihan: mengganti nilai kustom lama, isian kosong menghapusnya',
        (WidgetTester tester) async {
      Set<String>? result;
      await tester.pumpWidget(testApp(
        SizedBox(
          width: 600,
          child: IddsChipGroup<String>(
            multiple: true,
            options: const <IddsChipOption<String>>[
              IddsChipOption<String>(value: 'a', label: 'A')
            ],
            selected: const <String>{'a', 'lama'},
            onChanged: (Set<String> v) => result = v,
            customization: IddsChipCustomization.text(),
          ),
        ),
      ));
      await tester.tap(find.text('Kustomisasi: lama'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'baru');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result, <String>{'a', 'baru'});

      await tester.tap(find.text('Kustomisasi: lama'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result, <String>{'a'});
    });
  });
}

import 'dart:io';

void listTranslations(String rootPath) {
  // Searched for every text that ends with .hardcoded and stores them inside a list
  final libFolder = Directory("$rootPath\\lib");
  final files = libFolder.listSync(recursive: true);
  final hardcodedTexts = <String>[];
  for (final file in files) {
    if (file is File) {
      final text = file.readAsLinesSync();
      for (var line in text) {
        if (!line.contains(".hardcoded")) continue;

        // Clear the content
        final res = _clear(line, text);
        final startText = res.$1;
        final endText = res.$2;
        if (startText == -1 || endText == -1) continue;

        final content = line.substring(startText + 1, endText);
        hardcodedTexts.add(content);
      }
    }
  }

  // Prints the list of hardcoded texts
  print('Hardcoded texts (${hardcodedTexts.length}):');
  for (final hardcodedText in hardcodedTexts) {
    print(hardcodedText);
  }
}

void replaceTranslations(String rootPath) {
  final libFolder = Directory("$rootPath\\lib");
  final arbFolder = Directory("${libFolder.path}\\l10n");
  final arbReference = File("${arbFolder.path}\\app_it.arb");
  final arbText = arbReference.readAsLinesSync();

  final files = libFolder.listSync(recursive: true);
  for (final file in files) {
    if (file is File) {
      final text = file.readAsLinesSync();
      final newText = <String>[];
      bool rewriteFile = false;
      if (file.path.endsWith('poll_create_bottom_sheet.dart')) {
        print('here');
      }
      for (final line in text) {
        try {
          if (!line.contains(".hardcoded")) {
            newText.add(line);
            continue;
          }

          final res = _clear(line, text);
          final startText = res.$1;
          final endText = res.$2;
          if (startText == -1 || endText == -1) {
            newText.add(line);
            continue;
          }

          final content = line.substring(startText + 1, endText);
          final arbLine = arbText.firstWhere(
            (e) => e.contains(content),
            orElse: () => '',
          );
          if (arbLine.isEmpty) {
            newText.add(line);
            continue;
          }

          final key = arbLine.split('"')[1];

          final newLine = line
              .replaceFirst("'$content'", "context.locale.$key")
              .replaceFirst(".hardcoded", "");
          newText.add(newLine);
          rewriteFile = true;
        } catch (e) {
          print(e);
          continue;
        }
      }

      if (rewriteFile) {
        final newFile = File(file.path);
        newFile.writeAsStringSync(newText.join('\n'));
      }
    }
  }
}

(int, int) _clear(String line, List<String> text) {
  int? startText = line.indexOf('"');
  int? endText = line.lastIndexOf('"');
  if (startText == -1 || endText == -1 || startText == endText) {
    startText = line.indexOf("'");
    endText = line.lastIndexOf("'");
    if (startText == -1 || endText == -1) {
      // It means hardcoded is on a new line, merge with the previous
      final index = text.indexOf(line);
      final prevLine = text[index - 1];
      line = prevLine + line;
      startText = line.indexOf('"');
      endText = line.lastIndexOf('"');
      if (startText == -1 || endText == -1 || startText == endText) {
        startText = line.indexOf("'");
        endText = line.lastIndexOf("'");
      }
    }
  }
  return (startText, endText);
}

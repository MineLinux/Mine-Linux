#include "ApplicationCatalog.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QTemporaryDir>
#include <QVariantMap>

#include <iostream>

static bool writeDesktopEntry(const QString &directory, const QString &fileName,
                              const QString &contents)
{
    const QFileInfo target(QDir(directory).filePath(fileName));
    QDir().mkpath(target.absolutePath());
    QFile file(target.absoluteFilePath());
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) return false;
    file.write(contents.toUtf8());
    return true;
}

static bool require(bool condition, const char *message)
{
    if (!condition) std::cerr << "FAIL: " << message << '\n';
    return condition;
}

static QVariantMap findById(const QVariantList &applications, const QString &id)
{
    for (const QVariant &application : applications) {
        const QVariantMap item = application.toMap();
        if (item.value(QStringLiteral("id")).toString() == id) return item;
    }
    return {};
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    QTemporaryDir user;
    QTemporaryDir system;
    if (!user.isValid() || !system.isValid()) return 2;

    bool ok = true;
    ok &= require(writeDesktopEntry(user.path(), "org.example.editor.desktop",
        "[Desktop Entry]\nType=Application\nName=Editor (User)\nGenericName=Text Editor\n"
        "Icon=editor-user\nCategories=Utility;Development;;\nKeywords=edit;code;\nComment=Edit source files\n"),
        "write user application");
    ok &= require(writeDesktopEntry(system.path(), "org.example.editor.desktop",
        "[Desktop Entry]\nType=Application\nName=Editor (System)\nIcon=editor-system\n"),
        "write shadowed system application");
    ok &= require(writeDesktopEntry(system.path(), "org.example.localized.desktop",
        "[Desktop Entry]\nType=Application\nName=Default name\nName[fr_FR]=Nom\\sfrançais\n"
        "Categories=Utility;Development;;\nKeywords=edit\\;source;code;path\\\\name;line\\nfeed;\n"),
        "write localized and escaped metadata fixture");
    ok &= require(writeDesktopEntry(system.path(), "org.example.locale-fallback.desktop",
        "[Desktop Entry]\nType=Application\nName=Fallback default\nName[fr]=Nom de secours\n"
        "Categories=\nKeywords=first;;last;;\nKeywords[fr_FR]=mot\\;clé;français;\n"),
        "write language-fallback and empty-list fixture");
    ok &= require(writeDesktopEntry(system.path(), "org.example.hidden.desktop",
        "[Desktop Entry]\nType=Application\nName=Hidden\nHidden=true\n"),
        "write hidden application");
    ok &= require(writeDesktopEntry(user.path(), "org.example.masked.desktop",
        "[Desktop Entry]\nType=Application\nName=Hidden override\nHidden=true\n"),
        "write user hidden override");
    ok &= require(writeDesktopEntry(system.path(), "org.example.masked.desktop",
        "[Desktop Entry]\nType=Application\nName=Visible system fallback\n"),
        "write shadowed system fallback");
    ok &= require(writeDesktopEntry(system.path(), "org.example.missing-name.desktop",
        "[Desktop Entry]\nType=Application\nIcon=missing-name\n"),
        "write entry with missing display name");
    ok &= require(writeDesktopEntry(system.path(), "org.example.nodisplay.desktop",
        "[Desktop Entry]\nType=Application\nName=No Display\nNoDisplay=true\n"),
        "write NoDisplay application");
    ok &= require(writeDesktopEntry(system.path(), "org.example.link.desktop",
        "[Desktop Entry]\nType=Link\nName=Web Link\n"),
        "write non-application entry");
    ok &= require(writeDesktopEntry(system.path(), "org.example.zulu.desktop",
        "[Desktop Entry]\nType=Application\nName=Zulu\nIcon=zulu\n"),
        "write second visible application");
    ok &= require(writeDesktopEntry(system.path(), "A.desktop",
        "[Desktop Entry]\nType=Application\nName=Alpha\n"),
        "write one-character valid ID");
    ok &= require(writeDesktopEntry(system.path(), "1.desktop",
        "[Desktop Entry]\nType=Application\nName=Numeric\n"),
        "write digit-leading valid ID");
    ok &= require(writeDesktopEntry(system.path(), "bad name.desktop",
        "[Desktop Entry]\nType=Application\nName=Unsafe space ID\n"),
        "write entry with whitespace ID");
    ok &= require(writeDesktopEntry(system.path(), "bad;command.desktop",
        "[Desktop Entry]\nType=Application\nName=Unsafe command-like ID\n"),
        "write entry with command-like ID");
    ok &= require(writeDesktopEntry(system.path(), "_hidden-first.desktop",
        "[Desktop Entry]\nType=Application\nName=Leading punctuation ID\n"),
        "write entry with leading punctuation ID");
    ok &= require(writeDesktopEntry(system.path(), QString::fromUtf8("Mïne.desktop"),
        "[Desktop Entry]\nType=Application\nName=Unicode ID\n"),
        "write entry with non-ASCII ID");
    ok &= require(writeDesktopEntry(system.path(), QString(129, QLatin1Char('a')) + ".desktop",
        "[Desktop Entry]\nType=Application\nName=Overlong ID\n"),
        "write entry with overlong ID");
    ok &= require(writeDesktopEntry(system.path(), "org.example.only.desktop",
        "[Desktop Entry]\nType=Application\nName=Desktop-specific\nOnlyShowIn=MineDE;\n"),
        "write OnlyShowIn application");
    ok &= require(writeDesktopEntry(system.path(), "org.example.not.desktop",
        "[Desktop Entry]\nType=Application\nName=Hidden on MineDE\nNotShowIn=MineDE;\n"),
        "write NotShowIn application");
    ok &= require(writeDesktopEntry(system.path(), "org.example.missing-exec.desktop",
        "[Desktop Entry]\nType=Application\nName=Missing executable\nTryExec=minelinux-command-that-does-not-exist\n"),
        "write TryExec application");
    ok &= require(writeDesktopEntry(system.path(), "nested/org.example.nested.desktop",
        "[Desktop Entry]\nType=Application\nName=Nested app\n"),
        "write nested application");
    if (!ok) return 1;

    qputenv("XDG_CURRENT_DESKTOP", "MineDE");
    QLocale::setDefault(QLocale(QStringLiteral("fr_FR")));
    const QVariantList applications =
        ApplicationCatalog::discoverFromDirectories({user.path(), system.path()});
    if (applications.size() != 8) {
        std::cerr << "DEBUG: discovered " << applications.size() << " applications";
        for (const QVariant &entry : applications)
            std::cerr << " [" << entry.toMap().value(QStringLiteral("id")).toString().toStdString() << "]";
        std::cerr << '\n';
    }
    ok &= require(applications.size() == 8,
                  "hidden, invalid, desktop-incompatible and missing-TryExec entries are filtered");
    const QVariantMap editor = findById(applications, "org.example.editor");
    ok &= require(editor.value("name").toString() == "Editor (User)",
                  "user desktop entry shadows system entry");
    ok &= require(editor.value("genericName").toString() == "Text Editor",
                  "generic name metadata is retained");
    ok &= require(editor.value("categories").toStringList().contains("Development"),
                  "desktop categories are retained");
    ok &= require(editor.value("keywords").toStringList().contains("code"),
                  "desktop keywords are retained");
    const QVariantMap localized = findById(applications, "org.example.localized");
    ok &= require(!localized.isEmpty(), "localized fixture is discovered");
    ok &= require(localized.value("name").toString() == QString::fromUtf8("Nom français"),
                  "locale-specific display name is preferred");
    ok &= require(localized.value("categories").toStringList() == QStringList({"Utility", "Development", ""}),
                  "categories preserve an empty item before the required final separator");
    ok &= require(localized.value("keywords").toStringList() == QStringList({"edit;source", "code", "path\\name", "line\nfeed"}),
                  "escaped semicolon remains within a keyword");
    const QVariantMap fallback = findById(applications, "org.example.locale-fallback");
    ok &= require(fallback.value("name").toString() == QString::fromUtf8("Nom de secours"),
                  "language-only locale fallback is used when the regional translation is absent");
    ok &= require(fallback.value("keywords").toStringList() == QStringList({QString::fromUtf8("mot;clé"), "français"}),
                  "localized keyword lists are selected before escaped separators are parsed");
    ok &= require(fallback.value("categories").toStringList().isEmpty(),
                  "an empty metadata value is parsed as an empty list");
    ok &= require(fallback.value("keywords").toStringList() == QStringList({"first", "", "last", ""}),
                  "empty interior and trailing list elements are preserved before the terminating separator");
    ok &= require(findById(applications, "org.example.masked").isEmpty(),
                  "hidden user entry masks system entry");
    ok &= require(!findById(applications, "org.example.only").isEmpty(),
                  "OnlyShowIn matches the current desktop");
    ok &= require(findById(applications, "org.example.not").isEmpty(),
                  "NotShowIn hides the application on this desktop");
    ok &= require(findById(applications, "org.example.missing-exec").isEmpty(),
                  "missing TryExec hides the application");
    ok &= require(!findById(applications, "nested-org.example.nested").isEmpty(),
                  "nested desktop entries are discovered");
    ok &= require(applications.first().toMap().value("name").toString() == "Alpha" &&
                  applications.last().toMap().value("name").toString() == "Zulu",
                  "applications are sorted by display name");

    QLocale::setDefault(QLocale(QStringLiteral("en_US")));
    const QVariantMap defaultLocaleFallback = findById(
        ApplicationCatalog::discoverFromDirectories({user.path(), system.path()}),
        "org.example.locale-fallback");
    ok &= require(defaultLocaleFallback.value("keywords").toStringList() ==
                      QStringList({"first", "", "last", ""}),
                  "untranslated keyword lists preserve their trailing empty item");
    if (ok) std::cout << "MineLinux application catalog tests passed.\n";
    return ok ? 0 : 1;
}

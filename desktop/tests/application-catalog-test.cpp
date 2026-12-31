#include "ApplicationCatalog.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QTemporaryDir>
#include <QVariantMap>

#include <iostream>

static bool writeDesktopEntry(const QString &directory, const QString &fileName,
                              const QString &contents)
{
    QFile file(QDir(directory).filePath(fileName));
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    file.write(contents.toUtf8());
    return true;
}

static bool require(bool condition, const char *message)
{
    if (!condition)
        std::cerr << "FAIL: " << message << '\n';
    return condition;
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    QTemporaryDir user;
    QTemporaryDir system;
    if (!user.isValid() || !system.isValid())
        return 2;

    bool ok = true;
    ok &= require(writeDesktopEntry(user.path(), "org.example.editor.desktop",
        "[Desktop Entry]\nType=Application\nName=Editor (User)\nIcon=editor-user\n"),
        "write user application");
    ok &= require(writeDesktopEntry(system.path(), "org.example.editor.desktop",
        "[Desktop Entry]\nType=Application\nName=Editor (System)\nIcon=editor-system\n"),
        "write shadowed system application");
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
    if (!ok)
        return 1;

    const QVariantList applications =
        ApplicationCatalog::discoverFromDirectories({user.path(), system.path()});
    ok &= require(applications.size() == 4, "filter hidden, NoDisplay, non-application, nameless and unsafe-ID entries");
    if (applications.size() == 4) {
        const QVariantMap first = applications.at(0).toMap();
        const QVariantMap second = applications.at(1).toMap();
        const QVariantMap third = applications.at(2).toMap();
        const QVariantMap fourth = applications.at(3).toMap();
        ok &= require(first.value("name").toString() == "Alpha",
                      "one-character valid ID is discovered");
        ok &= require(second.value("id").toString() == "org.example.editor",
                      "user desktop entry shadows system entry");
        ok &= require(second.value("name").toString() == "Editor (User)",
                      "user application metadata is retained");
        ok &= require(third.value("name").toString() == "Numeric",
                      "digit-leading valid ID is discovered");
        ok &= require(fourth.value("name").toString() == "Zulu",
                      "visible applications are sorted by display name");
    }
    if (ok)
        std::cout << "MineLinux application catalog tests passed.\n";
    return ok ? 0 : 1;
}

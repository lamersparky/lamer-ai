#pragma once

#include <QObject>
#include <QVariantMap>
#include <QDBusServiceWatcher>
#include <QtQml/qqmlregistration.h>

class LamerBridge : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY snapshotChanged)
    Q_PROPERTY(bool modelReady READ modelReady NOTIFY snapshotChanged)
    Q_PROPERTY(int progress READ progress NOTIFY snapshotChanged)
    Q_PROPERTY(QString status READ status NOTIFY snapshotChanged)
    Q_PROPERTY(QString detail READ detail NOTIFY snapshotChanged)
    Q_PROPERTY(QString transcript READ transcript NOTIFY snapshotChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit LamerBridge(QObject *parent = nullptr);

    bool connected() const { return connected_; }
    bool busy() const { return busy_; }
    bool modelReady() const { return modelReady_; }
    int progress() const { return progress_; } // -1 means indeterminate/no percentage.
    QString status() const { return status_; }
    QString detail() const { return detail_; }
    QString transcript() const { return transcript_; }
    QString errorMessage() const { return errorMessage_; }

    Q_INVOKABLE void refresh();
    Q_INVOKABLE void sendMessage(const QString &message);
    Q_INVOKABLE void clearConversation();
    Q_INVOKABLE void loadModel();
    Q_INVOKABLE void showDesktopApp();

signals:
    void connectedChanged();
    void snapshotChanged();
    void errorMessageChanged();

private:
    void setConnected(bool connected);
    void setErrorMessage(const QString &message);
    void callVoidMethod(const QString &method);

    static constexpr auto kService = "org.lamersparky.LamerAI";
    static constexpr auto kPath = "/org/lamersparky/LamerAI";
    static constexpr auto kInterface = "org.lamersparky.LamerAI";

    QDBusServiceWatcher serviceWatcher_;
    bool connected_ = false;
    bool busy_ = false;
    bool modelReady_ = false;
    bool refreshPending_ = false;
    int progress_ = -1;
    QString status_ = QStringLiteral("Lamer AI is ready to connect");
    QString detail_ = QStringLiteral("Open this widget to connect to your local assistant.");
    QString transcript_;
    QString errorMessage_;
};

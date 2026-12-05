#include "lamerbridge.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusReply>
#include <QDBusError>
#include <QVariant>

namespace {
QDBusMessage methodCall(const QString &method)
{
    return QDBusMessage::createMethodCall(
        QStringLiteral("org.lamersparky.LamerAI"),
        QStringLiteral("/org/lamersparky/LamerAI"),
        QStringLiteral("org.lamersparky.LamerAI"), method);
}
}

LamerBridge::LamerBridge(QObject *parent)
    : QObject(parent),
      serviceWatcher_(QString::fromLatin1(kService), QDBusConnection::sessionBus(),
                      QDBusServiceWatcher::WatchForOwnerChange)
{
    connect(&serviceWatcher_, &QDBusServiceWatcher::serviceOwnerChanged,
            this, [this](const QString &, const QString &, const QString &newOwner) {
        setConnected(!newOwner.isEmpty());
        if (!newOwner.isEmpty())
            refresh();
    });

}

void LamerBridge::setConnected(bool connected)
{
    if (connected_ == connected)
        return;
    connected_ = connected;
    emit connectedChanged();
}

void LamerBridge::setErrorMessage(const QString &message)
{
    if (errorMessage_ == message)
        return;
    errorMessage_ = message;
    emit errorMessageChanged();
}

void LamerBridge::refresh()
{
    if (refreshPending_)
        return;

    refreshPending_ = true;
    auto *watcher = new QDBusPendingCallWatcher(
        QDBusConnection::sessionBus().asyncCall(methodCall(QStringLiteral("GetSnapshot"))), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        refreshPending_ = false;
        QDBusPendingReply<QVariantMap> reply = *watcher;
        watcher->deleteLater();
        if (reply.isError()) {
            setConnected(false);
            // A service activation can take a moment on first click. Keep this quiet
            // until the user actually tries to send or load a model.
            return;
        }

        setConnected(true);
        const QVariantMap snapshot = reply.value();
        busy_ = snapshot.value(QStringLiteral("busy")).toBool();
        modelReady_ = snapshot.value(QStringLiteral("modelReady")).toBool();
        progress_ = snapshot.value(QStringLiteral("progress"), -1).toInt();
        status_ = snapshot.value(QStringLiteral("status")).toString();
        detail_ = snapshot.value(QStringLiteral("detail")).toString();
        transcript_ = snapshot.value(QStringLiteral("transcript")).toString();
        setErrorMessage(QString());
        emit snapshotChanged();
    });
}

void LamerBridge::sendMessage(const QString &message)
{
    const QString cleaned = message.trimmed();
    if (cleaned.isEmpty())
        return;
    if (!connected_ || !modelReady_ || busy_) {
        setErrorMessage(!modelReady_ ? QStringLiteral("Load a model before chatting.")
                                    : QStringLiteral("Lamer AI is busy with another task."));
        return;
    }

    QDBusMessage call = methodCall(QStringLiteral("SendMessage"));
    call << cleaned;
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(call), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        QDBusPendingReply<bool> reply = *watcher;
        watcher->deleteLater();
        if (reply.isError() || !reply.value())
            setErrorMessage(reply.isError() ? reply.error().message()
                                            : QStringLiteral("The message could not be submitted."));
        else
            setErrorMessage(QString());
        refresh();
    });
}

void LamerBridge::clearConversation()
{
    if (!connected_) {
        setErrorMessage(QStringLiteral("Lamer AI is still connecting. Try again in a moment."));
        return;
    }

    auto *watcher = new QDBusPendingCallWatcher(
        QDBusConnection::sessionBus().asyncCall(methodCall(QStringLiteral("ClearConversation"))), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        QDBusPendingReply<bool> reply = *watcher;
        watcher->deleteLater();
        if (reply.isError()) {
            setErrorMessage(reply.error().message());
        } else if (!reply.value()) {
            setErrorMessage(QStringLiteral("Chat could not be cleared while a reply, model startup, or plugin task is running."));
        } else {
            setErrorMessage(QString());
        }
        refresh();
    });
}

void LamerBridge::callVoidMethod(const QString &method)
{
    auto *watcher = new QDBusPendingCallWatcher(
        QDBusConnection::sessionBus().asyncCall(methodCall(method)), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        QDBusPendingReply<> reply = *watcher;
        watcher->deleteLater();
        if (reply.isError())
            setErrorMessage(reply.error().message());
        else
            setErrorMessage(QString());
        refresh();
    });
}

void LamerBridge::loadModel()
{
    auto *watcher = new QDBusPendingCallWatcher(
        QDBusConnection::sessionBus().asyncCall(methodCall(QStringLiteral("LoadModel"))), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        QDBusPendingReply<bool> reply = *watcher;
        watcher->deleteLater();
        if (reply.isError())
            setErrorMessage(reply.error().message());
        else if (!reply.value())
            setErrorMessage(QStringLiteral("Choose a GGUF model in the full Lamer AI studio first."));
        else
            setErrorMessage(QString());
        refresh();
    });
}

void LamerBridge::showDesktopApp()
{
    callVoidMethod(QStringLiteral("ShowWindow"));
}

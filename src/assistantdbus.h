#pragma once

#include <QDBusAbstractAdaptor>
#include <QVariantMap>

class AssistantPopup;

class AssistantDBusAdaptor final : public QDBusAbstractAdaptor
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.lamersparky.LamerAI")

public:
    explicit AssistantDBusAdaptor(AssistantPopup *parent);

public slots:
    QVariantMap GetSnapshot() const;
    QString GetTranscriptHtml() const;
    bool SendMessage(const QString &message);
    bool ClearConversation();
    bool LoadModel();
    bool UnloadModel();
    bool SelectModel(const QString &path);
    bool PauseResumePlugin();
    bool CancelPlugin();
    void ShowWindow();
};

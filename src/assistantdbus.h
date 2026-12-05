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
    bool SendMessage(const QString &message);
    bool ClearConversation();
    bool LoadModel();
    void ShowWindow();
};

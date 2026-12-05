#include "assistantdbus.h"
#include "assistantpopup.h"

AssistantDBusAdaptor::AssistantDBusAdaptor(AssistantPopup *parent)
    : QDBusAbstractAdaptor(parent)
{
    setAutoRelaySignals(true);
}

QVariantMap AssistantDBusAdaptor::GetSnapshot() const
{
    const auto *assistant = qobject_cast<const AssistantPopup *>(parent());
    return assistant ? assistant->plasmoidSnapshot() : QVariantMap{};
}

bool AssistantDBusAdaptor::SendMessage(const QString &message)
{
    auto *assistant = qobject_cast<AssistantPopup *>(parent());
    return assistant && assistant->submitMessageFromPlasmoid(message);
}

bool AssistantDBusAdaptor::ClearConversation()
{
    auto *assistant = qobject_cast<AssistantPopup *>(parent());
    return assistant && assistant->clearConversationFromPlasmoid();
}

bool AssistantDBusAdaptor::LoadModel()
{
    auto *assistant = qobject_cast<AssistantPopup *>(parent());
    return assistant && assistant->loadModelFromPlasmoid();
}

void AssistantDBusAdaptor::ShowWindow()
{
    if (auto *assistant = qobject_cast<AssistantPopup *>(parent()))
        assistant->showWindow();
}

#pragma once

#include "plugins/kjvscannerplugin.h"
#include "plugins/willstoryplugin.h"

#include <QFile>
#include <QJsonObject>
#include <QMainWindow>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QPointer>
#include <QProcess>
#include <QSystemTrayIcon>
#include <QStackedWidget>
#include <QSize>
#include <QTimer>
#include <QVariantMap>
#include <QStringList>
#include <QVector>

#include <functional>

class QAction;
class QCheckBox;
class QComboBox;
class QLabel;
class QLineEdit;
class QMenu;
class QPlainTextEdit;
class QProgressBar;
class QPushButton;
class QSpinBox;
class QTextBrowser;
class QWidgetAction;
class QCloseEvent;

class AssistantPopup final : public QMainWindow
{
    Q_OBJECT

public:
    explicit AssistantPopup(QWidget *parent = nullptr);
    ~AssistantPopup() override;
    void showTrayIcon();
    void showWindow();
    QVariantMap plasmoidSnapshot() const;
    QString plasmoidTranscriptHtml() const;
    bool submitMessageFromPlasmoid(const QString &message);
    bool clearConversationFromPlasmoid();
    bool loadModelFromPlasmoid();
    bool unloadModelFromPlasmoid();
    bool selectModelFromPlasmoid(const QString &path);
    bool pauseResumePluginFromPlasmoid();
    bool cancelPluginFromPlasmoid();

protected:
    void closeEvent(QCloseEvent *event) override;
    bool eventFilter(QObject *watched, QEvent *event) override;

private slots:
    void handleTrayActivation(QSystemTrayIcon::ActivationReason reason);
    void chooseModelFile();
    void chooseChatTextFile();
    void clearChatAttachment();
    void loadOrUnloadModel();
    void unloadModel();
    void forceUnloadModel();
    void sendMessage();
    void checkServerHealth();
    void handleServerFinished(int exitCode, QProcess::ExitStatus exitStatus);
    void chooseScannerInput();
    void chooseScannerOutput();
    void chooseChunkOutputDirectory();
    void chunkKjvDocument();
    void handleKjvWorkWindowElapsed();
    void beginKjvScheduledRest();
    void endKjvScheduledRest();
    void startKjvScan();
    void stopKjvScan();
    void processNextKjvSection();
    void togglePauseAutomations();
    void updateSystemTelemetry();
    void updateActivityIndicator();
    void updateKdeLauncherProgress(double progress, bool visible);
    void chooseWillFolder();
    void chooseWillOutput();
    void startWillStoryRun();
    void stopWillStoryRun();
    void processNextWillBatch();
    void submitWillStoryBatch(const WillStoryBatch &batch, bool correctionAttempt);
    void handleWillStoryAnswer(const WillStoryBatch &batch, const QString &answer, const QString &error, bool correctionAttempt);

private:
    using ChatCompletionHandler = std::function<void(const QString &, const QString &)>;

    void buildInterface();
    void populateModels();
    QString findServerExecutable() const;
    QString selectedModelPath() const;
    void setStatus(const QString &text, const QString &state);
    void setTaskStatusTooltipEnabled(bool enabled);
    void setBusy(bool busy);
    void appendMessage(const QString &speaker, const QString &text, bool userMessage);
    void clearConversation();
    void appendPluginOutput(const QString &text);
    void positionPopup();
    void showPopup(bool atCursor = false);
    void showChatAtCursor();
    void applyViewMode(int mode, bool shouldActivateWindow = true);
    void finishViewModeTransition(quint64 transitionSerial, const QSize &targetSize, int retry);
    void showChatPage();
    void toggleAboutPage();
    void togglePluginsPage();
    void handleWillWorkWindowElapsed();
    void beginWillScheduledRest();
    void endWillScheduledRest();
    void beginHealthCheck();
    void requestChatCompletion();
    void trimConversationHistory();
    void postChatRequest(const QJsonObject &requestBody, ChatCompletionHandler handler);
    void stopServer();
    void beginServerShutdown(bool force);
    void loadPromptModules();
    void populatePromptModuleSelector(QComboBox *selector, QPlainTextEdit *editor);
    void finishKjvScan(const QString &message, bool successful);
    void finishWillStoryRun(const QString &message, bool successful);
    QJsonObject makeChatRequest() const;
    QJsonObject makeKjvRequest(const QString &section, const QString &sectionLabel) const;
    QJsonObject makeWillStoryRequest(const WillStoryBatch &batch, bool correctionAttempt = false) const;

    struct PromptModule {
        QString name;
        QString body;
        QString path;
    };
    QVector<PromptModule> promptModules_;
    bool promptModulesLoaded_ = false;

    QSystemTrayIcon trayIcon_;
    QLabel *appIconLabel_ = nullptr;
    QWidget *sidebar_ = nullptr;
    QWidget *heroBanner_ = nullptr;
    QPushButton *chatButton_ = nullptr;
    QPushButton *viewButton_ = nullptr;
    QAction *globalChatAction_ = nullptr;
    QAction *viewTooltipStatusAction_ = nullptr;
    QLabel *chatPromptLabel_ = nullptr;
    QLabel *activityStatusLabel_ = nullptr;
    QProgressBar *activityProgressBar_ = nullptr;
    QMenu *trayMenu_ = nullptr;
    QLabel *taskMenuStatusLabel_ = nullptr;
    QLabel *taskMenuDetailLabel_ = nullptr;
    QProgressBar *taskMenuProgressBar_ = nullptr;
    QAction *taskTooltipStatusAction_ = nullptr;
    bool showTaskStatusInTooltip_ = true;
    QWidget *central_ = nullptr;
    QComboBox *modelCombo_ = nullptr;
    QLabel *statusLabel_ = nullptr;
    QLabel *modelInfoLabel_ = nullptr;
    QLabel *attachedFileLabel_ = nullptr;
    QLabel *scannerProgressLabel_ = nullptr;
    QPushButton *loadButton_ = nullptr;
    QPushButton *forceUnloadButton_ = nullptr;
    QPushButton *sendButton_ = nullptr;
    QPushButton *clearButton_ = nullptr;
    QPushButton *aboutButton_ = nullptr;
    QPushButton *pluginsButton_ = nullptr;
    QPushButton *attachFileButton_ = nullptr;
    QPushButton *removeAttachmentButton_ = nullptr;
    QPushButton *scanStartButton_ = nullptr;
    QPushButton *scanStopButton_ = nullptr;
    QPushButton *scanPauseButton_ = nullptr;
    QSpinBox *scannerDelaySeconds_ = nullptr;
    QLabel *systemStatusLabel_ = nullptr;
    QStackedWidget *pageStack_ = nullptr;
    QWidget *chatPage_ = nullptr;
    QWidget *pluginPage_ = nullptr;
    QWidget *aboutPage_ = nullptr;
    QTextBrowser *aboutView_ = nullptr;
    QTextBrowser *chatView_ = nullptr;
    QPlainTextEdit *promptEdit_ = nullptr;
    QComboBox *chatPromptModules_ = nullptr;
    QPlainTextEdit *scannerInstructionsEdit_ = nullptr;
    QComboBox *scannerPromptModules_ = nullptr;
    QPlainTextEdit *scannerOutputView_ = nullptr;
    QLineEdit *scannerInputEdit_ = nullptr;
    QLineEdit *scannerOutputEdit_ = nullptr;
    QSpinBox *scannerChunkSize_ = nullptr;
    QLineEdit *chunkOutputDirectoryEdit_ = nullptr;
    QSpinBox *documentChunkSize_ = nullptr;
    QPushButton *chunkDocumentButton_ = nullptr;
    QCheckBox *groupChunksCheckBox_ = nullptr;
    QSpinBox *chunksPerFolder_ = nullptr;
    QCheckBox *scannerAutoRestCheckBox_ = nullptr;
    QSpinBox *scannerWorkMinutes_ = nullptr;
    QSpinBox *scannerRestMinutes_ = nullptr;
    QProgressBar *scannerProgress_ = nullptr;
    QComboBox *pluginSelector_ = nullptr;
    QStackedWidget *pluginWorkflowStack_ = nullptr;
    QLineEdit *willFolderEdit_ = nullptr;
    QLineEdit *willOutputEdit_ = nullptr;
    QPlainTextEdit *willInstructionsEdit_ = nullptr;
    QComboBox *willPromptModules_ = nullptr;
    QPlainTextEdit *willOutputView_ = nullptr;
    QSpinBox *willFilesPerBatch_ = nullptr;
    QSpinBox *willDelaySeconds_ = nullptr;
    QPushButton *willStartButton_ = nullptr;
    QPushButton *willStopButton_ = nullptr;
    QPushButton *willPauseButton_ = nullptr;
    QLabel *willProgressLabel_ = nullptr;
    QProgressBar *willProgress_ = nullptr;

    QProcess serverProcess_;
    QNetworkAccessManager network_;
    QPointer<QNetworkReply> activeChatReply_;
    QPointer<QNetworkReply> activeContextEraseReply_;
    QTimer healthTimer_;
    QTimer startupTimeout_;
    QTimer requestWatchdogTimer_;
    QTimer serverKillTimer_;
    QString serverExecutable_;
    QString logPath_;
    QString modelPath_;
    QString apiBaseUrl_;
    QString attachedFilePath_;
    QString attachedFileName_;
    QString attachedFileContents_;
    int serverPort_ = 0;
    int transcriptRevision_ = 0;
    bool modelReady_ = false;
    bool stoppingServer_ = false;
    bool waitingForHealth_ = false;
    bool forceUnloadInProgress_ = false;
    bool requestWatchdogExpired_ = false;
    QVector<QJsonObject> conversation_;
    bool hasInitialPosition_ = false;
    int viewMode_ = 1; // 0 = full screen, 1 = medium, 2 = micro
    quint64 viewModeChangeSerial_ = 0;

    KjvScannerPlugin kjvScanner_;
    QFile scannerOutputFile_;
    QString scannerOutputPath_;
    QString scannerInstructions_;
    int scannerSectionNumber_ = 0;
    bool scannerRunning_ = false;
    bool scannerStopRequested_ = false;
    bool scannerRequestInFlight_ = false;
    bool scannerPaused_ = false;
    bool scannerScheduledRestPending_ = false;
    bool scannerScheduledRestActive_ = false;
    qint64 scannerWorkWindowRemainingMs_ = 0;
    double latestTemperatureC_ = -1.0;
    qint64 latestTotalMemoryMB_ = -1;
    qint64 latestServerRssMB_ = -1;
    qint64 latestAvailableMemoryMB_ = -1;
    QTimer scannerDelayTimer_;
    QTimer systemTelemetryTimer_;
    QTimer scannerWorkWindowTimer_;
    QTimer scannerScheduledRestTimer_;

    WillStoryPlugin willStory_;
    QFile willOutputFile_;
    QString willOutputPath_;
    QString willInstructions_;
    int willRequestedFilesPerBatch_ = 9;
    bool willRunning_ = false;
    bool willStopRequested_ = false;
    bool willPaused_ = false;
    bool willRequestInFlight_ = false;
    bool pendingWillCorrection_ = false;
    WillStoryBatch pendingWillCorrectionBatch_;
    QTimer willNextBatchTimer_;
    QTimer willWorkWindowTimer_;
    QTimer willScheduledRestTimer_;
    QCheckBox *willAutoRestCheckBox_ = nullptr;
    QSpinBox *willWorkMinutes_ = nullptr;
    QSpinBox *willRestMinutes_ = nullptr;
    qint64 willWorkWindowRemainingMs_ = 0;
    bool willScheduledRestPending_ = false;
    bool willScheduledRestActive_ = false;
};

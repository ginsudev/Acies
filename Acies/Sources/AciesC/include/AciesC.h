//
//  AciesC.h
//  Acies
//

#import <AVKit/AVKit.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// For classes that some versions of iOS don't have. Linking to one normally would stop the tweak loading there.
/// Only use them behind an `#available` check.
#define ACIES_WEAK_CLASS __attribute__((weak_import))

#pragma mark - Lock screen

/// A Live Activity in the notification list. From iOS 16, Apple's media player is one of them.
ACIES_WEAK_CLASS @interface CSListItem : NSObject
@property (nonatomic, readonly, nullable) NSString *groupingIdentifier;
@end

/// An item above the notifications. On iOS 15, Apple's media player is one of them.
@interface CSAdjunctListItem : NSObject
@property (nonatomic, readonly, nullable) NSString *identifier;
@end

@interface CSCoverSheetViewController : UIViewController
@end

ACIES_WEAK_CLASS @interface SBSBackgroundContentDefinition : NSObject
@property (nonatomic, readonly, nullable) NSString *clientBundleIdentifier;
@end

/// A request to show content on the lock screen.
@interface SBSLockScreenContentAction : NSObject
@property (nonatomic, readonly, nullable) SBSBackgroundContentDefinition *configurationObject;
@end

@interface UIViewController (AciesPrivate)
- (BOOL)_canShowWhileLocked;
@end

#pragma mark - Now playing

@interface SBApplication : NSObject
@property (nonatomic, readonly, nullable) NSString *bundleIdentifier;
@property (nonatomic, readonly, nullable) NSString *displayName;
@end

@interface SBApplicationController : NSObject
+ (nullable instancetype)sharedInstance;
- (nullable SBApplication *)applicationWithBundleIdentifier:(NSString *)identifier;
@end

/// The process that's playing.
@interface MRClient : NSObject
@property (nonatomic, readonly, nullable) NSString *bundleIdentifier;
@property (nonatomic, readonly, nullable) NSString *parentApplicationBundleIdentifier;
@property (nonatomic, readonly, nullable) NSString *displayName;
@end

typedef NS_ENUM(unsigned int, MRCommand) {
    MRCommandTogglePlayPause = 2,
    MRCommandNextTrack = 4,
    MRCommandPreviousTrack = 5,
};

extern NSString *const kMRMediaRemoteNowPlayingInfoDidChangeNotification;
extern NSString *const kMRMediaRemoteNowPlayingApplicationDidChangeNotification;
extern NSString *const kMRMediaRemoteNowPlayingApplicationIsPlayingDidChangeNotification;

extern NSString *const kMRMediaRemoteNowPlayingInfoTitle;
extern NSString *const kMRMediaRemoteNowPlayingInfoArtist;
extern NSString *const kMRMediaRemoteNowPlayingInfoArtworkData;
extern NSString *const kMRMediaRemoteNowPlayingInfoDuration;
extern NSString *const kMRMediaRemoteNowPlayingInfoElapsedTime;
extern NSString *const kMRMediaRemoteNowPlayingInfoPlaybackRate;
extern NSString *const kMRMediaRemoteNowPlayingInfoTimestamp;

Boolean MRMediaRemoteSendCommand(MRCommand command, NSDictionary *_Nullable userInfo);
void MRMediaRemoteSetElapsedTime(double elapsedTime);
void MRMediaRemoteGetNowPlayingInfo(dispatch_queue_t queue, void (^completion)(NSDictionary *_Nullable info)) NS_SWIFT_DISABLE_ASYNC;
void MRMediaRemoteGetNowPlayingClient(dispatch_queue_t queue, void (^completion)(MRClient *_Nullable client)) NS_SWIFT_DISABLE_ASYNC;
void MRMediaRemoteGetNowPlayingApplicationIsPlaying(dispatch_queue_t queue, void (^completion)(Boolean isPlaying)) NS_SWIFT_DISABLE_ASYNC;

#pragma mark - Audio routes

@interface MRAVOutputDevice : NSObject
/// Only the normal mode, unless the device has others such as noise cancellation or transparency.
@property (nonatomic, readonly, nullable) NSArray<NSString *> *availableBluetoothListeningModes;
@property (nonatomic, readonly, nullable) NSString *currentBluetoothListeningMode;
@end

@interface MRAVConcreteOutputDevice : MRAVOutputDevice
- (BOOL)setCurrentBluetoothListeningMode:(NSString *)mode error:(NSError *_Nullable *_Nullable)error;
@end

@interface MPAVRoute : NSObject
@property (nonatomic, readonly, nullable) NSString *routeName;
@property (nonatomic, readonly) BOOL isDeviceSpeakerRoute;
@property (nonatomic, readonly) BOOL isAirpodsRoute;
@property (nonatomic, readonly) BOOL isHomePodRoute;
@property (nonatomic, readonly) BOOL isCarplayRoute;
@property (nonatomic, readonly) BOOL isAppleTVRoute;
@property (nonatomic, readonly) BOOL isStereoPair;
@property (nonatomic, readonly) BOOL isHeadphonesRoute;
@end

@interface MPAVOutputDeviceRoute : MPAVRoute
@property (nonatomic, readonly, nullable) MRAVOutputDevice *logicalLeaderOutputDevice;
@end

@class MPAVRoutingController;

@protocol MPAVRoutingControllerDelegate <NSObject>
@optional
- (void)routingControllerAvailableRoutesDidChange:(MPAVRoutingController *)controller;
- (void)routingController:(MPAVRoutingController *)controller pickedRoutesDidChange:(NSArray<MPAVRoute *> *)routes;
@end

@interface MPAVRoutingController : NSObject
@property (nonatomic, weak, nullable) id<MPAVRoutingControllerDelegate> delegate;
@property (nonatomic, readonly, nullable) MPAVRoute *pickedRoute;
- (instancetype)initWithName:(NSString *)name;
@end

@interface AVRoutePickerView (AciesPrivate)
- (void)_routePickerButtonTapped:(nullable id)sender;
@end

#pragma mark - Volume

@class MPVolumeController;

@protocol MPVolumeControllerDelegate <NSObject>
@optional
- (void)volumeController:(MPVolumeController *)controller volumeValueDidChange:(float)value;
@end

@interface MPVolumeController : NSObject
@property (nonatomic, weak, nullable) id<MPVolumeControllerDelegate> delegate;
@property (nonatomic) float volumeValue;
@end

NS_ASSUME_NONNULL_END

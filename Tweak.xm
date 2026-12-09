#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

static void OptCleanCachesNow(BOOL cleanSubdirs) {
    [[NSURLCache sharedURLCache] removeAllCachedResponses];

    if (!cleanSubdirs) return;

    NSArray<NSString *> *paths = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
    NSString *cacheDir = paths.firstObject;
    if (cacheDir.length == 0) return;

    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray<NSString *> *items = [fm contentsOfDirectoryAtPath:cacheDir error:nil];
    for (NSString *item in items) {
        if ([item isEqualToString:@"Snapshots"] || [item hasPrefix:@"WebKit"]) {
            continue;
        }
        NSString *fullPath = [cacheDir stringByAppendingPathComponent:item];
        [fm removeItemAtPath:fullPath error:nil];
    }
}

__attribute__((constructor))
static void OptAutoCacheCleanerInit(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSNotificationCenter *center = [NSNotificationCenter defaultCenter];

        [center addObserverForName:UIApplicationDidReceiveMemoryWarningNotification
                            object:nil
                             queue:nil
                        usingBlock:^(__unused NSNotification *note) {
            OptCleanCachesNow(YES);
        }];

        [center addObserverForName:UIApplicationDidEnterBackgroundNotification
                            object:nil
                             queue:nil
                        usingBlock:^(__unused NSNotification *note) {
            OptCleanCachesNow(NO);
        }];
    });
}

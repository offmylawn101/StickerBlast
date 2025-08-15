#ifndef TDLibBridge_h
#define TDLibBridge_h

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TDLibBridge : NSObject

+ (instancetype)shared;

- (void)startWithDatabasePath:(NSString *)databasePath;
- (void)stop;

- (void)sendJSON:(NSString *)json;
- (nullable NSString *)receiveJSON:(double)timeout;

- (BOOL)isStarted;

@end

NS_ASSUME_NONNULL_END

#endif /* TDLibBridge_h */
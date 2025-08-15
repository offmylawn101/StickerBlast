#import "TDLibBridge.h"
#include <td/telegram/td_json_client.h>
#include <td/telegram/td_log.h>

@implementation TDLibBridge {
    void *_client;
    BOOL _started;
}

+ (instancetype)shared {
    static TDLibBridge *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[TDLibBridge alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _client = nullptr;
        _started = NO;
        
        // Set log verbosity
        td_set_log_verbosity_level(2);
    }
    return self;
}

- (void)dealloc {
    [self stop];
}

- (void)startWithDatabasePath:(NSString *)databasePath {
    if (_started) {
        return;
    }
    
    _client = td_json_client_create();
    _started = YES;
    
    NSLog(@"TDLib client started with database path: %@", databasePath);
}

- (void)stop {
    if (!_started || !_client) {
        return;
    }
    
    // Send close request
    NSString *closeRequest = @"{\"@type\":\"close\"}";
    td_json_client_send(_client, [closeRequest UTF8String]);
    
    // Destroy client
    td_json_client_destroy(_client);
    _client = nullptr;
    _started = NO;
    
    NSLog(@"TDLib client stopped");
}

- (void)sendJSON:(NSString *)json {
    if (!_started || !_client) {
        NSLog(@"TDLib client not started, cannot send: %@", json);
        return;
    }
    
    td_json_client_send(_client, [json UTF8String]);
}

- (nullable NSString *)receiveJSON:(double)timeout {
    if (!_started || !_client) {
        return nil;
    }
    
    const char *result = td_json_client_receive(_client, timeout);
    if (result == nullptr) {
        return nil;
    }
    
    return [NSString stringWithUTF8String:result];
}

- (BOOL)isStarted {
    return _started;
}

@end
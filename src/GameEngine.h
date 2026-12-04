#import <Foundation/Foundation.h>

@interface GameEngine : NSObject

@property (nonatomic, assign) NSInteger health;
@property (nonatomic, assign) NSInteger gold;
@property (nonatomic, strong) NSString *currentScene;
@property (nonatomic, strong) NSMutableArray *inventory;

- (void)resetGame;
- (NSString *)processAction:(NSString *)action;

@endF
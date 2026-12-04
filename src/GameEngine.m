#import "GameEngine.h"

@implementation GameEngine

- (instancetype)init {
    self = [super init];
    if (self) {
        [self resetGame];
    }
    return self;
}

- (void)resetGame {
    self.health = 100;
    self.gold = 20;
    self.currentScene = @"start";
    self.inventory = [NSMutableArray arrayWithObject:@"Rusty Dagger"];
}

- (NSString *)processAction:(NSString *)action {
    NSString *title = @"";
    NSString *story = @"";
    NSArray *choices = @[];

    if ([action isEqualToString:@"start"] || [action isEqualToString:@"restart"]) {
        [self resetGame];
        title = @"The Whispering Crossroads";
        story = @"You stand at the edge of the Elderwood. Mist curls around ancient stone pillars. A shadowed path leads into the dark forest, while a torchlit trail winds toward an abandoned watchtower.";
        choices = @[
            @{@"id": @"forest", @"label": @"Enter the Dark Forest"},
            @{@"id": @"tower", @"label": @"Climb the Watchtower"}
        ];
    }
    else if ([action isEqualToString:@"forest"]) {
        title = @"Ambush in the Mist";
        story = @"A forest goblin leaps from the ferns! You defend yourself with your dagger, taking a scratch, but you spot a glowing pouch dropped in the mud.";
        self.health -= 20;
        self.gold += 35;
        choices = @[
            @{@"id": @"chest", @"label": @"Inspect the Hollow Oak"},
            @{@"id": @"town", @"label": @"Head to Silverbrook Village"}
        ];
    }
    else if ([action isEqualToString:@"tower"]) {
        title = @"The Watchtower's Secret";
        story = @"At the top of the crumbling stairs, you find an old ranger's chest containing a Healing Potion and a Silver Key.";
        if (![self.inventory containsObject:@"Silver Key"]) {
            [self.inventory addObject:@"Silver Key"];
            [self.inventory addObject:@"Healing Potion"];
        }
        choices = @[
            @{@"id": @"chest", @"label": @"Descend to the Hollow Oak"},
            @{@"id": @"town", @"label": @"Walk to Silverbrook Village"}
        ];
    }
    else if ([action isEqualToString:@"chest"]) {
        if ([self.inventory containsObject:@"Silver Key"]) {
            title = @"The Ancient Vault";
            story = @"Your Silver Key clicks into the iron-bound chest hidden inside the oak! Inside lies the Crown of Dawn and 100 Gold.";
            self.gold += 100;
            if (![self.inventory containsObject:@"Crown of Dawn"]) {
                [self.inventory addObject:@"Crown of Dawn"];
            }
            choices = @[
                @{@"id": @"town", @"label": @"Return Victorious to Town"}
            ];
        } else {
            title = @"Locked Tight";
            story = @"A heavy iron chest rests inside the hollow tree, but it requires a Silver Key to unlock.";
            choices = @[
                @{@"id": @"tower", @"label": @"Search the Watchtower"},
                @{@"id": @"town", @"label": @"Head to Silverbrook Village"}
            ];
        }
    }
    else if ([action isEqualToString:@"heal"]) {
        if ([self.inventory containsObject:@"Healing Potion"]) {
            [self.inventory removeObject:@"Healing Potion"];
            self.health = MIN(100, self.health + 40);
            title = @"Refreshed & Ready";
            story = @"You drink the crimson Healing Potion. Warmth spreads through your veins, restoring your strength.";
        } else {
            title = @"No Potions Left";
            story = @"You search your satchel, but you don't have a Healing Potion.";
        }
        choices = @[
            @{@"id": @"town", @"label": @"Continue to Silverbrook Village"}
        ];
    }
    else if ([action isEqualToString:@"town"]) {
        title = @"Silverbrook Tavern";
        story = @"The warm glow of the tavern welcomes you. Bards sing of your journey as you count your gold by the fire. Quest Complete!";
        choices = @[
            @{@"id": @"restart", @"label": @"Play Again"}
        ];
    }

    if (self.health <= 0) {
        self.health = 0;
        title = @"Fallen in Battle";
        story = @"Your journey ends in the shadows of Elderwood. Every hero learns from defeat.";
        choices = @[
            @{@"id": @"restart", @"label": @"Try Again"}
        ];
    }

    NSMutableArray *allChoices = [choices mutableCopy];
    if ([self.inventory containsObject:@"Healing Potion"] && self.health < 100 && ![action isEqualToString:@"town"]) {
        [allChoices addObject:@{@"id": @"heal", @"label": @"Drink Healing Potion (+40 HP)"}];
    }

    NSDictionary *responseDict = @{
        @"health": @(self.health),
        @"gold": @(self.gold),
        @"inventory": self.inventory,
        @"title": title,
        @"story": story,
        @"choices": allChoices
    };

    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:responseDict options:0 error:nil];
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}

@end
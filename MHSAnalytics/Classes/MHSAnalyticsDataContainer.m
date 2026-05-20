//
//  MHSAnalyticsDataContainer.m
//  MHSRecommendAnalyticsSDK
//
//  Created by 东东 on 2022/7/6.
//

#import "MHSAnalyticsDataContainer.h"
#import "NSDate+MHSExtension.h"
#import "NSString+MHSDeviceInfo.h"
#import <UIKit/UIKit.h>
@interface MHSAnalyticsDataContainer()
@property (nonatomic, strong, readwrite) NSMutableDictionary<NSString *,id> *baseProperties;


@end

@implementation MHSAnalyticsDataContainer

+ (instancetype)dataContainer
{
    static MHSAnalyticsDataContainer *_container;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _container = [[MHSAnalyticsDataContainer alloc] init];
    });
    return _container;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.pageMap = [NSMutableDictionary dictionary];
        self.ignorePageList = [NSArray array];
        [self cacheContextData];
        [self cacheContainerData];
    }
    return self;
}

- (void)cacheContextData
{
    BOOL isIPad = [MHSAnalyticsDataContainer isIPad];
    self.contextProperties = [NSMutableDictionary dictionary];
    self.contextProperties[@"ip"] = [NSString ftsp_getDeviceIPAdress];
    self.contextProperties[@"os"] = @"iOS";
    self.contextProperties[@"osVersion"] = UIDevice.currentDevice.systemVersion;
    self.contextProperties[@"manufacturer"] = isIPad ? @"iPad" : @"iPhone";
    self.contextProperties[@"dimensionDictModel"] = isIPad ? @"iPad" : @"iPhone";
    self.contextProperties[@"appVersion"] = NSBundle.mainBundle.infoDictionary[@"CFBundleShortVersionString"];
    self.contextProperties[@"platformType"] = isIPad ? @"iPad" : @"app";
}

- (void)cacheContainerData
{
    self.baseProperties = [NSMutableDictionary dictionary];
    self.baseProperties[@"eventTime"] = [NSDate mhs_currentDateNormalFormat];
    self.baseProperties[@"userType"] = @"user";
    self.baseProperties[@"context"] = self.contextProperties;
}

- (void)updateBaseProperties:(NSMutableDictionary<NSString *,id> *)baseProperties
{
    self.baseProperties = baseProperties;
    self.baseProperties[@"context"] = self.contextProperties;
}

- (void)updateUserId:(NSString *)userId
{
    self.baseProperties[@"userId"] = userId;
}
- (void)updateUserType:(NSString *)userType
{
    self.baseProperties[@"userType"] = userType;
}
- (void)updateUserTypeWithType:(MHSAnalyticsUserType)userType
{
    self.baseProperties[@"userType"] = (userType == MHSAnalyticsUserTypeArtist) ? @"artist" : @"user";
}


#pragma mark - setter
- (void)setPageLocalURL:(NSString *)pageLocalURL
{
    if (pageLocalURL == nil || pageLocalURL.length == 0) return;
    NSData *jsonData = [NSData dataWithContentsOfFile:pageLocalURL];
    NSDictionary *data = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingAllowFragments error:nil];
    if (data[@"PAGEPV"]) {
        self.pageMap = data[@"PAGEPV"];
    }
    if (data[@"ignorePageList"]) {
        self.ignorePageList = data[@"ignorePageList"];
    }
}
    
static NSInteger isIPad = -1;
+ (BOOL)isIPad {
    if (isIPad < 0) {
        // [[[UIDevice currentDevice] model] isEqualToString:@"iPad"] 无法判断模拟器 iPad，所以改为以下方式
        isIPad = UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad ? 1 : 0;
    }
    return isIPad > 0;
}
@end

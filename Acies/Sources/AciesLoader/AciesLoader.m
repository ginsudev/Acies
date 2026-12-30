//
//  AciesLoader.m
//  Acies
//

#import <AciesTweak.h>

__attribute__((constructor)) static void init() {
    [AciesTweak setup];
}

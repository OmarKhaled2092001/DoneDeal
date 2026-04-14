//
//  Task.h
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


typedef NS_ENUM(NSInteger, TaskPriority) {
    TaskPriorityLow = 0,
    TaskPriorityMedium,
    TaskPriorityHigh
};

typedef NS_ENUM(NSInteger, TaskStatus) {
    TaskStatusToDo = 0,
    TaskStatusInProgress,
    TaskStatusDone
};

@interface Task : NSObject  <NSCoding>

@property (nonatomic, strong) NSString *taskId;
@property (nonatomic, strong) NSString *name;
@property (nonatomic, strong) NSString *taskDescription;
@property (nonatomic, assign) TaskPriority priority;
@property (nonatomic, assign) TaskStatus status;
@property (nonatomic, strong) NSDate *date;

@end

NS_ASSUME_NONNULL_END

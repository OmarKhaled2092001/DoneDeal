//
//  Task.m
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import "Task.h"

@implementation Task


-(void)encodeWithCoder:(NSCoder *)coder{
    [coder encodeObject:self.taskId forKey:@"taskId"];
    [coder encodeObject:self.name forKey:@"name"];
    [coder encodeObject:self.taskDescription forKey:@"taskDescription"];
    [coder encodeInteger:self.priority forKey:@"priority"];
    [coder encodeInteger:self.status forKey:@"status"];
    [coder encodeObject:self.date forKey:@"date"];
}


-(instancetype)initWithCoder:(NSCoder *)coder{
    self = [super init];
    
    if (self) {
        self.taskId = [coder decodeObjectForKey:@"taskId"];
        self.name = [coder decodeObjectForKey:@"name"];
        self.taskDescription = [coder decodeObjectForKey:@"taskDescription"];
        self.priority = [coder decodeIntegerForKey:@"priority"];
        self.status = [coder decodeIntegerForKey:@"status"];
        self.date = [coder decodeObjectForKey:@"date"];
    }
    
    return self;
}


- (BOOL)isEqual:(id)object {
    if (self == object) return YES;
    if (![object isKindOfClass:[Task class]]) return NO;
    
    Task *other = (Task *)object;
    return [self.taskId isEqualToString:other.taskId];
}


- (NSUInteger)hash {
    return [self.taskId hash];
}

@end

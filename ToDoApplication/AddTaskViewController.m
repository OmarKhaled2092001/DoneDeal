//
//  AddTaskViewController.m
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import "AddTaskViewController.h"
#import "Task.h"
#import <UserNotifications/UserNotifications.h>

@interface AddTaskViewController ()

@end

@implementation AddTaskViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"New Task";
    UIBarButtonItem *cancelButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancelTapped)];
    self.navigationItem.leftBarButtonItem = cancelButton;
    
    self.descriptionTextView.layer.borderColor = [UIColor separatorColor].CGColor;
    self.descriptionTextView.layer.borderWidth = 0.5;
    self.descriptionTextView.layer.cornerRadius = 5;
    
    self.statusSegment.selectedSegmentIndex = 0;
    self.statusSegment.enabled = NO;
    
    self.datePicker.minimumDate = [NSDate date];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}


- (void)cancelTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}



- (void)addTaskPressed:(UIButton *)sender{
    
    NSString *cleanName = [self.nameTextField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    
    if (cleanName.length == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Oops" message:@"Please enter a task name." preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil];

        [alert addAction:okAction];
        
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    
    Task *newTask = [[Task alloc] init];
    
    newTask.taskId = [[NSUUID UUID] UUIDString];
    newTask.name = cleanName;
    newTask.taskDescription = self.descriptionTextView.text;
    newTask.priority = self.prioritySegment.selectedSegmentIndex;
    newTask.status = TaskStatusToDo;
    newTask.date = self.datePicker.date;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSData *data = [defaults objectForKey:@"tasks"];
    NSMutableArray *tasksArray;
    
    if (data) {
        tasksArray = [[NSKeyedUnarchiver unarchiveObjectWithData:data] mutableCopy];
    } else {
        tasksArray = [[NSMutableArray alloc] init];
    }
    
    [tasksArray addObject:newTask];
    NSData *updatedData = [NSKeyedArchiver archivedDataWithRootObject:tasksArray];
    [defaults setObject:updatedData forKey:@"tasks"];
    
    
    [self scheduleNotificationForTask:newTask];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TaskAdded" object:nil];
    
    
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)scheduleNotificationForTask:(Task *)task {
    if ([task.date compare:[NSDate date]] != NSOrderedDescending) {
        return;
    }
    
    [[UNUserNotificationCenter currentNotificationCenter] getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) {
        if (settings.authorizationStatus != UNAuthorizationStatusAuthorized) {
            return;
        }
        
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = @"Task Reminder!";
        content.body = task.name;
        content.sound = [UNNotificationSound defaultSound];
        
        NSDateComponents *triggerDate = [[NSCalendar currentCalendar] components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay|NSCalendarUnitHour|NSCalendarUnitMinute fromDate:task.date];
        
        UNCalendarNotificationTrigger *trigger = [UNCalendarNotificationTrigger triggerWithDateMatchingComponents:triggerDate repeats:NO];
        
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:task.taskId content:content trigger:trigger];
        
        [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
    }];
}


- (void)attachFilePressed:(UIButton *)sender {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Coming Soon" message:@"File attachment will be available in a future update." preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}


- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

@end

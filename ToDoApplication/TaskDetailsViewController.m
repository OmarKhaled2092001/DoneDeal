//
//  TaskDetailsViewController.m
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import "TaskDetailsViewController.h"
#import <UserNotifications/UserNotifications.h>

@interface TaskDetailsViewController ()


@property (nonatomic, assign) BOOL isEditMode;

@end

@implementation TaskDetailsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.descriptionTextView.layer.borderColor = [UIColor separatorColor].CGColor;
    self.descriptionTextView.layer.borderWidth = 0.5;
    self.descriptionTextView.layer.cornerRadius = 5;
    
    
    self.isEditMode = NO;
    
    
    UIBarButtonItem *editButton = [[UIBarButtonItem alloc] initWithTitle:@"Edit" style:UIBarButtonItemStylePlain target:self action:@selector(editTapped:)];
    self.navigationItem.rightBarButtonItem = editButton;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
    
    [self populateData];
    [self toggleFieldsEnable:NO];
    
}


- (void)populateData {
    
    if (self.currentTask) {
        
        self.nameTextField.text = self.currentTask.name;
        self.descriptionTextView.text = self.currentTask.taskDescription;
        self.prioritySegment.selectedSegmentIndex = self.currentTask.priority;
        self.statusSegment.selectedSegmentIndex = self.currentTask.status;
        self.datePicker.date = self.currentTask.date;
        self.fileNameLabel.text = @"No file attached";
    }
    
}


- (void)toggleFieldsEnable:(BOOL)isEnabled {
    self.nameTextField.enabled = isEnabled;
    self.descriptionTextView.editable = isEnabled;
    self.prioritySegment.enabled = isEnabled;
    self.statusSegment.enabled = isEnabled;
    self.datePicker.enabled = isEnabled;
    self.attachFileButton.enabled = isEnabled;
    
    
    if (isEnabled) {
        if (self.currentTask.status == TaskStatusInProgress) {
            
            [self.statusSegment setEnabled:NO forSegmentAtIndex:0];
            
        } else if (self.currentTask.status == TaskStatusDone) {
            
            [self.statusSegment setEnabled:NO forSegmentAtIndex:0];
            [self.statusSegment setEnabled:NO forSegmentAtIndex:1];
        }
    }
    
    UIColor *disabledColor = [UIColor secondarySystemGroupedBackgroundColor];
    UIColor *enabledColor = [UIColor systemBackgroundColor];
    
    self.nameTextField.backgroundColor = isEnabled ? enabledColor : disabledColor;
    self.descriptionTextView.backgroundColor = isEnabled ? enabledColor : disabledColor;
}



- (IBAction)editTapped:(UIBarButtonItem *)sender {
    
    if (!self.isEditMode) {
        self.isEditMode = YES;
        sender.title = @"Save";
        sender.style = UIBarButtonItemStyleDone;
        [self toggleFieldsEnable:YES];
    } else {
        if ([self saveChanges]) {
            self.isEditMode = NO;
            sender.title = @"Edit";
            sender.style = UIBarButtonItemStylePlain;
            [self toggleFieldsEnable:NO];
        }
    }
    
}


- (BOOL)saveChanges {
    NSString *cleanName = [self.nameTextField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    
    if (cleanName.length == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Oops" message:@"Task name cannot be empty." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return NO;
    }
    
    self.currentTask.name = cleanName;
    self.currentTask.taskDescription = self.descriptionTextView.text;
    self.currentTask.priority = self.prioritySegment.selectedSegmentIndex;
    self.currentTask.status = self.statusSegment.selectedSegmentIndex;
    self.currentTask.date = self.datePicker.date;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSData *data = [defaults objectForKey:@"tasks"];
    
    if (!data) {
        return NO;
    }
    
    NSMutableArray *tasksArray = [[NSKeyedUnarchiver unarchiveObjectWithData:data] mutableCopy];
    
    for (int i = 0; i < tasksArray.count; i++) {
        Task *task = tasksArray[i];
        if ([task.taskId isEqualToString:self.currentTask.taskId]) {
            [tasksArray replaceObjectAtIndex:i withObject:self.currentTask];
            break;
        }
    }
    
    NSData *updatedData = [NSKeyedArchiver archivedDataWithRootObject:tasksArray];
    [defaults setObject:updatedData forKey:@"tasks"];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TaskAdded" object:nil];
    return YES;
}



/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/


- (IBAction)attachFilePressed:(UIButton *)sender {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Coming Soon" message:@"File attachment will be available in a future update." preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}


- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

@end

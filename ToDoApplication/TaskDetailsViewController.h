//
//  TaskDetailsViewController.h
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import <UIKit/UIKit.h>
#import "Task.h"

NS_ASSUME_NONNULL_BEGIN

@interface TaskDetailsViewController : UIViewController


@property (strong, nonatomic) Task *currentTask;

@property (weak, nonatomic) IBOutlet UITextField *nameTextField;
@property (weak, nonatomic) IBOutlet UITextView *descriptionTextView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegment;
@property (weak, nonatomic) IBOutlet UISegmentedControl *statusSegment;
@property (weak, nonatomic) IBOutlet UIDatePicker *datePicker;
@property (weak, nonatomic) IBOutlet UILabel *fileNameLabel;

@property (weak, nonatomic) IBOutlet UIButton *attachFileButton;

- (IBAction)editTapped:(UIBarButtonItem *)sender;
- (IBAction)attachFilePressed:(UIButton *)sender;


@end

NS_ASSUME_NONNULL_END

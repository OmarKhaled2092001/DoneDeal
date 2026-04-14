//
//  AddTaskViewController.h
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddTaskViewController : UIViewController

@property (weak, nonatomic) IBOutlet UITextField *nameTextField;
@property (weak, nonatomic) IBOutlet UITextView *descriptionTextView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegment;
@property (weak, nonatomic) IBOutlet UISegmentedControl *statusSegment;
@property (weak, nonatomic) IBOutlet UIDatePicker *datePicker;
@property (weak, nonatomic) IBOutlet UILabel *fileNameLabel;


- (IBAction)attachFilePressed:(UIButton *)sender;
- (IBAction)addTaskPressed:(UIButton *)sender;



@end

NS_ASSUME_NONNULL_END

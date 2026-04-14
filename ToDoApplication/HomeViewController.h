//
//  ViewController.h
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import <UIKit/UIKit.h>

@interface HomeViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (weak, nonatomic) IBOutlet UITableView *tableView;

@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegmentedControl;



- (IBAction)segmentChanged:(UISegmentedControl *)sender;

@end


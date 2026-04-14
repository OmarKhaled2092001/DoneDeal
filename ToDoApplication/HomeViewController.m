//
//  ViewController.m
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import "HomeViewController.h"
#import "Task.h"
#import "TaskTableViewCell.h"
#import <UserNotifications/UserNotifications.h>
#import "TaskDetailsViewController.h"


@interface HomeViewController () <UISearchResultsUpdating>

@property (nonatomic, strong) NSMutableArray<Task *> *highPriorityTasks;
@property (nonatomic, strong) NSMutableArray<Task *> *mediumPriorityTasks;
@property (nonatomic, strong) NSMutableArray<Task *> *lowPriorityTasks;

@property (nonatomic, strong) NSMutableArray<Task *> *filteredTasks;

@property (nonatomic, strong) UISearchController *searchController;
@property (nonatomic, strong) NSMutableArray<Task *> *searchResults;



@end

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.

    self.highPriorityTasks = [[NSMutableArray alloc] init];
    self.mediumPriorityTasks = [[NSMutableArray alloc] init];
    self.lowPriorityTasks = [[NSMutableArray alloc] init];
    self.filteredTasks = [[NSMutableArray alloc] init];
    
    self.searchResults = [[NSMutableArray alloc] init];
        
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(loadTasksFromUserDefaults) name:@"TaskAdded" object:nil];

    
    self.searchController = [[UISearchController alloc] initWithSearchResultsController:nil];
    self.searchController.searchResultsUpdater = self;
    self.searchController.obscuresBackgroundDuringPresentation = NO;
    self.searchController.searchBar.placeholder = @"Search Tasks...";
    
    self.navigationItem.searchController = self.searchController;
    self.definesPresentationContext = YES;
}


- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self loadTasksFromUserDefaults];
}

- (void)loadTasksFromUserDefaults {
    
    [self.highPriorityTasks removeAllObjects];
    [self.mediumPriorityTasks removeAllObjects];
    [self.lowPriorityTasks removeAllObjects];
    [self.filteredTasks removeAllObjects];

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSData *savedData = [defaults objectForKey:@"tasks"];

    if (savedData) {
        NSArray *savedTasks = [NSKeyedUnarchiver unarchiveObjectWithData:savedData];
        
        NSInteger currentTabStatus = self.tabBarController.selectedIndex;
        
        for (Task *task in savedTasks) {
            
            if (task.status == currentTabStatus) {
                            
                if (task.priority == TaskPriorityHigh) {
                    [self.highPriorityTasks addObject:task];
                } else if (task.priority == TaskPriorityMedium) {
                    [self.mediumPriorityTasks addObject:task];
                } else {
                    [self.lowPriorityTasks addObject:task];
                }
                
            }
            
        }
        
    }

    [self segmentChanged:self.prioritySegmentedControl];
}


- (void)segmentChanged:(UISegmentedControl *)sender{
    
    [self.filteredTasks removeAllObjects];
        
    if (sender.selectedSegmentIndex == 1) {
        [self.filteredTasks addObjectsFromArray:self.lowPriorityTasks];
    } else if (sender.selectedSegmentIndex == 2) {
        [self.filteredTasks addObjectsFromArray:self.mediumPriorityTasks];
    } else if (sender.selectedSegmentIndex == 3) {
        [self.filteredTasks addObjectsFromArray:self.highPriorityTasks];
    }
    
    [self.tableView reloadData];
    
    [self updateEmptyState];
}


- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    
    if ([self isFiltering]) {
        return 1;
    }
    
    if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
        return 3;
    }
    return 1;
}


- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section{
    
    if ([self isFiltering] || self.tableView.backgroundView != nil) {
            return nil;
    }
    
    if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
        if (section == 0) {
            return @"High Priority";
        }
        
        if (section == 1) {
            return @"Medium Priority";
        }
        
        if (section == 2) {
            return @"Low Priority";
        }
    }
    
    return nil;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if ([self isFiltering]) {
        return self.searchResults.count;
    }
    
    if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
        if (section == 0) {
            return self.highPriorityTasks.count;
        }
        
        if (section == 1) {
            return self.mediumPriorityTasks.count;
        }
        
        if (section == 2) {
            return self.lowPriorityTasks.count;
        }
    }
    
    return self.filteredTasks.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    TaskTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TaskCell" forIndexPath:indexPath];
    
    Task *currentTask;
    
    if ([self isFiltering]) {
        currentTask = self.searchResults[indexPath.row];
    } else if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
        
        if (indexPath.section == 0) {
            currentTask = self.highPriorityTasks[indexPath.row];
        } else if (indexPath.section == 1) {
            currentTask = self.mediumPriorityTasks[indexPath.row];
        } else if (indexPath.section == 2) {
            currentTask = self.lowPriorityTasks[indexPath.row];
        }
        
    } else {
        
        currentTask = self.filteredTasks[indexPath.row];
    }
    
    
    cell.titleLabel.text = currentTask.name;
    cell.descriptionLabel.text = currentTask.taskDescription;
    
    
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        [formatter setDateFormat:@"dd MMM yyyy - hh:mm a"];
    });
    cell.dateLabel.text = [formatter stringFromDate:currentTask.date];
    cell.dateLabel.textColor = [UIColor colorWithRed:0.290 green:0.424 blue:0.969 alpha:1.0];
    
    if (currentTask.priority == TaskPriorityHigh) {
        cell.priorityIndicatorView.backgroundColor = [UIColor colorWithRed:1.0 green:0.420 blue:0.420 alpha:1.0];
    } else if (currentTask.priority == TaskPriorityMedium) {
        cell.priorityIndicatorView.backgroundColor = [UIColor colorWithRed:1.0 green:0.663 blue:0.302 alpha:1.0];
    } else {
        cell.priorityIndicatorView.backgroundColor = [UIColor colorWithRed:0.318 green:0.812 blue:0.400 alpha:1.0];
    }
    
    cell.priorityIndicatorView.layer.cornerRadius = 4;
    cell.priorityIndicatorView.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMinXMaxYCorner;
    
    
    switch (currentTask.status) {
        case TaskStatusToDo:
            cell.statusBadgeLabel.text = @"  TO-DO  ";
            cell.statusBadgeLabel.textColor = [UIColor colorWithRed:0.290 green:0.424 blue:0.969 alpha:1.0];
            cell.statusBadgeLabel.backgroundColor = [UIColor colorWithRed:0.290 green:0.424 blue:0.969 alpha:0.12];
            break;
        case TaskStatusInProgress:
            cell.statusBadgeLabel.text = @"  IN PROGRESS  ";
            cell.statusBadgeLabel.textColor = [UIColor colorWithRed:1.0 green:0.663 blue:0.302 alpha:1.0];
            cell.statusBadgeLabel.backgroundColor = [UIColor colorWithRed:1.0 green:0.663 blue:0.302 alpha:0.12];
            break;
        case TaskStatusDone:
            cell.statusBadgeLabel.text = @"  DONE  ";
            cell.statusBadgeLabel.textColor = [UIColor colorWithRed:0.318 green:0.812 blue:0.400 alpha:1.0];
            cell.statusBadgeLabel.backgroundColor = [UIColor colorWithRed:0.318 green:0.812 blue:0.400 alpha:0.12];
            break;
    }
    

    cell.cardView.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    cell.cardView.layer.cornerRadius = 10;
    

    if (self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
        cell.cardView.layer.shadowOpacity = 0;
        cell.cardView.layer.borderWidth = 0.5;
        cell.cardView.layer.borderColor = [UIColor separatorColor].CGColor;
    } else {
        cell.cardView.layer.borderWidth = 0;
        cell.cardView.layer.shadowColor = [UIColor blackColor].CGColor;
        cell.cardView.layer.shadowOffset = CGSizeMake(0, 2);
        cell.cardView.layer.shadowOpacity = 0.08;
        cell.cardView.layer.shadowRadius = 6;
    }
    cell.cardView.layer.masksToBounds = NO;
    
    cell.titleLabel.textColor = [UIColor labelColor];
    cell.descriptionLabel.textColor = [UIColor secondaryLabelColor];
        
    return cell;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    Task *selectedTask;
    
    if ([self isFiltering]) {
        selectedTask = self.searchResults[indexPath.row];
    } else if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
        
        if (indexPath.section == 0) {
            selectedTask = self.highPriorityTasks[indexPath.row];
        } else if (indexPath.section == 1) {
            selectedTask = self.mediumPriorityTasks[indexPath.row];
        } else {
            selectedTask = self.lowPriorityTasks[indexPath.row];
        }
        
    } else {
        
        selectedTask = self.filteredTasks[indexPath.row];
    }
    
    TaskDetailsViewController *detailsVC = [self.storyboard instantiateViewControllerWithIdentifier:@"TaskDetailsVC"];
    
    detailsVC.currentTask = selectedTask;
    
    [self.navigationController pushViewController:detailsVC animated:YES];
}


- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (editingStyle == UITableViewCellEditingStyleDelete) {
            
        Task *taskToDelete;
        
        if ([self isFiltering]) {
            
            taskToDelete = self.searchResults[indexPath.row];
            [self.searchResults removeObjectAtIndex:indexPath.row];
            [self removeTaskFromPriorityArrays:taskToDelete];
            [self.filteredTasks removeObject:taskToDelete];
            
        } else if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
            
            if (indexPath.section == 0) {
                
                taskToDelete = self.highPriorityTasks[indexPath.row];
                [self.highPriorityTasks removeObjectAtIndex:indexPath.row];
                
            } else if (indexPath.section == 1) {
                
                taskToDelete = self.mediumPriorityTasks[indexPath.row];
                [self.mediumPriorityTasks removeObjectAtIndex:indexPath.row];
                
            } else {
                
                taskToDelete = self.lowPriorityTasks[indexPath.row];
                [self.lowPriorityTasks removeObjectAtIndex:indexPath.row];
                
            }
                        
        } else {
            
            taskToDelete = self.filteredTasks[indexPath.row];
            [self.filteredTasks removeObjectAtIndex:indexPath.row];
            
            [self removeTaskFromPriorityArrays:taskToDelete];
        }
            
        [self deleteTaskFromPersistentStore:taskToDelete];
            
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
        
        [self updateEmptyState];
    }
}


- (void)deleteTaskFromPersistentStore:(Task *)taskToDelete {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSData *data = [defaults objectForKey:@"tasks"];
    
    if (data) {
        NSMutableArray *tasksArray = [[NSKeyedUnarchiver unarchiveObjectWithData:data] mutableCopy];
        
        for (int i = 0; i < tasksArray.count; i++) {
            Task *current = tasksArray[i];
            if ([current.taskId isEqualToString:taskToDelete.taskId]) {
                [tasksArray removeObjectAtIndex:i];
                break;
            }
        }
        
        NSData *updatedData = [NSKeyedArchiver archivedDataWithRootObject:tasksArray];
        [defaults setObject:updatedData forKey:@"tasks"];
    }
}

- (void)removeTaskFromPriorityArrays:(Task *)task {
    
    if (task.priority == TaskPriorityHigh) {
        
        [self.highPriorityTasks removeObject:task];
        
    } else if (task.priority == TaskPriorityMedium) {
        
        [self.mediumPriorityTasks removeObject:task];
        
    } else {
        
        [self.lowPriorityTasks removeObject:task];
        
    }
}


- (BOOL)isFiltering {
    return self.searchController.isActive && self.searchController.searchBar.text.length > 0;
}


- (void)updateSearchResultsForSearchController:(UISearchController *)searchController {
    NSString *searchText = searchController.searchBar.text;
    [self.searchResults removeAllObjects];
    
    if (searchText.length > 0) {
        NSMutableArray *sourceArray = [[NSMutableArray alloc] init];
        
        if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
            [sourceArray addObjectsFromArray:self.highPriorityTasks];
            [sourceArray addObjectsFromArray:self.mediumPriorityTasks];
            [sourceArray addObjectsFromArray:self.lowPriorityTasks];
        } else {
            [sourceArray addObjectsFromArray:self.filteredTasks];
        }
        
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"name CONTAINS[cd] %@", searchText];
        self.searchResults = [[sourceArray filteredArrayUsingPredicate:predicate] mutableCopy];
    }
    
    [self.tableView reloadData];
    [self updateEmptyState];
}


- (void)updateEmptyState {
    BOOL isEmpty = NO;
    NSString *message = @"";
    NSString *iconName = @"";

    if ([self isFiltering]) {
        
        isEmpty = (self.searchResults.count == 0);
        message = @"No tasks match your search.";
        iconName = @"magnifyingglass";
        
    } else if (self.prioritySegmentedControl.selectedSegmentIndex == 0) {
        
        NSInteger totalTasks = self.highPriorityTasks.count + self.mediumPriorityTasks.count + self.lowPriorityTasks.count;
        isEmpty = (totalTasks == 0);
        message = @"No tasks yet\nTap + to create your first task";
        iconName = @"checklist";
        
    } else {
        
        isEmpty = (self.filteredTasks.count == 0);
        message = @"No tasks in this priority level.";
        iconName = @"tray";
    }

    if (isEmpty) {
        UIView *emptyView = [[UIView alloc] initWithFrame:self.tableView.bounds];

        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:56 weight:UIImageSymbolWeightLight];
        UIImageView *imageView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:iconName withConfiguration:config]];
        imageView.tintColor = [UIColor colorWithRed:0.290 green:0.424 blue:0.969 alpha:0.4];
        imageView.contentMode = UIViewContentModeScaleAspectFit;
        imageView.translatesAutoresizingMaskIntoConstraints = NO;

        UILabel *messageLabel = [[UILabel alloc] init];
        messageLabel.text = message;
        messageLabel.textColor = [UIColor tertiaryLabelColor];
        messageLabel.numberOfLines = 0;
        messageLabel.textAlignment = NSTextAlignmentCenter;
        messageLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        messageLabel.translatesAutoresizingMaskIntoConstraints = NO;

        [emptyView addSubview:imageView];
        [emptyView addSubview:messageLabel];

        [NSLayoutConstraint activateConstraints:@[
            [imageView.centerXAnchor constraintEqualToAnchor:emptyView.centerXAnchor],
            [imageView.centerYAnchor constraintEqualToAnchor:emptyView.centerYAnchor constant:-50],
            [imageView.widthAnchor constraintEqualToConstant:80],
            [imageView.heightAnchor constraintEqualToConstant:80],

            [messageLabel.topAnchor constraintEqualToAnchor:imageView.bottomAnchor constant:20],
            [messageLabel.leadingAnchor constraintEqualToAnchor:emptyView.leadingAnchor constant:40],
            [messageLabel.trailingAnchor constraintEqualToAnchor:emptyView.trailingAnchor constant:-40]
        ]];

        self.tableView.backgroundView = emptyView;
    } else {
        self.tableView.backgroundView = nil;
    }
}


- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end

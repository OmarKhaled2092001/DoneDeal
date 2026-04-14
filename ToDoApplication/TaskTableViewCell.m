//
//  TaskTableViewCell.m
//  ToDoApplication
//
//  Created by Omar Khaled Jaafar on 01/04/2026.
//

#import "TaskTableViewCell.h"

@implementation TaskTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.statusBadgeLabel = [[UILabel alloc] init];
    self.statusBadgeLabel.font = [UIFont systemFontOfSize:9 weight:UIFontWeightBold];
    self.statusBadgeLabel.textAlignment = NSTextAlignmentCenter;
    self.statusBadgeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusBadgeLabel.layer.cornerRadius = 4;
    self.statusBadgeLabel.clipsToBounds = YES;
    
    [self.cardView addSubview:self.statusBadgeLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.statusBadgeLabel.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:8],
        [self.statusBadgeLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-10],
        [self.statusBadgeLabel.heightAnchor constraintEqualToConstant:18],
        [self.statusBadgeLabel.widthAnchor constraintGreaterThanOrEqualToConstant:50]
    ]];
    
    self.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    self.descriptionLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    self.dateLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
}

@end

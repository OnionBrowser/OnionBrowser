//
//  WelcomeViewController.swift
//  OnionBrowser
//
//  Created by Benjamin Erhart on 02.05.23.
//  Copyright © 2023 Tigas Ventures, LLC (Mike Tigas)
//
//  This file is part of Onion Browser. See LICENSE file for redistribution terms.
//

import UIKit

class WelcomeViewController: UIViewController {

	@IBOutlet weak var titleLb: UILabel! {
		didSet {
			titleLb.text = String(format: NSLocalizedString("Welcome to %@", comment: "Placeholder is 'Onion Browser'"), Bundle.main.displayName)
		}
	}

	@IBOutlet weak var bodyLb: UILabel! {
		didSet {
			bodyLb.text = NSLocalizedString("You're one step closer to private browsing.", comment: "")
		}
	}

	@IBOutlet weak var nextBt: UIButton! {
		didSet {
			nextBt.setTitle(NSLocalizedString("Next", comment: ""))
		}
	}

	@IBAction
	func next() {
		Settings.didWelcome = true

		// Do not get in the way of the user after a fresh install.
		// Advertising the new lockdown mode support will only be done,
		// when this installation is an update.
		Settings.updateAdvertiseLockdownMode = true

		Task {
			await view.sceneDelegate?.show(await OrbotManager.shared.checkStatus())
		}
	}
}

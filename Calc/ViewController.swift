//
//  ViewController.swift
//  Calc
//
//  Created by user251348 on 11/7/24.
//

import UIKit

class ViewController: UIViewController {

    
    @IBOutlet var calc_text: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    var number1: Double = 0.0
    var number2: Double = 0.0
    var lastOp: String = ""
    var error: Bool = false
    var newNum: Bool = false

    func prep() {
        if newNum {
            calc_text.text! = ""
        }
    }
    
    func addToInput(text: String) {
        if error {
            clear()
        }
        if newNum {
            calc_text.text! = ""
            newNum = false
        }
        calc_text.text! += text
    }
    
    func operation(op: String) {
        if calc_text.text! != "" && Double(calc_text.text!) != nil {
            number1 = Double(calc_text.text!)!
            lastOp = op
            newNum = true
        }
    }
    
    func clear() {
        calc_text.text! = ""
        lastOp = ""
        error = false
        number1 = 0.0
        number2 = 0.0
        newNum = false
    }
    
    @IBAction func clearClick(_ sender: Any) {
        clear()
    }
    @IBAction func zeroClicked(_ sender: Any) {
        addToInput(text: "0")
    }
    @IBAction func oneClick(_ sender: Any) {
        addToInput(text: "1")
    }
    @IBAction func twoClick(_ sender: Any) {
        addToInput(text: "2")
    }
    @IBAction func threeClick(_ sender: Any) {
        addToInput(text: "3")
    }
    @IBAction func fourClick(_ sender: Any) {
        addToInput(text: "4")
    }
    @IBAction func fiveClick(_ sender: Any) {
        addToInput(text: "5")
    }
    @IBAction func sixClick(_ sender: Any) {
        addToInput(text: "6")
    }
    @IBAction func sevenClick(_ sender: Any) {
        addToInput(text: "7")
    }
    @IBAction func eightClick(_ sender: Any) {
        addToInput(text: "8")
    }
    @IBAction func nineClick(_ sender: Any) {
        addToInput(text: "9")
    }
    @IBAction func sumClick(_ sender: Any) {
        operation(op: "+")
    }
    @IBAction func subClick(_ sender: Any) {
        operation(op: "-")
    }
    @IBAction func mulClick(_ sender: Any) {
        operation(op: "*")
    }
    @IBAction func divClick(_ sender: Any) {
        operation(op: "/")
    }
    @IBAction func powClick(_ sender: Any) {
        operation(op: "^")
    }
    @IBAction func proClick(_ sender: Any) {
        operation(op: "%")
    }
    @IBAction func logClick(_ sender: Any) {
        if Double(calc_text.text!) == nil {
            return
        }
        number1 = Double(calc_text.text!)!
        if number1 <= 0 {
            calc_text.text! = "ln(x) tylko dla x>0"
            error = true
        } else {
            number1 = log(number1)
            calc_text.text! = String(number1)
        }
    }
    @IBAction func eClick(_ sender: Any) {
        calc_text.text! = ""
        addToInput(text: String(exp(1.0)))
    }
    @IBAction func piClick(_ sender: Any) {
        calc_text.text! = ""
        addToInput(text: String(Double.pi))
    }
    @IBAction func dotClick(_ sender: Any) {
        if !calc_text.text!.contains(".") {
            calc_text.text! += "."
        }
    }
    @IBAction func backspace(_ sender: Any) {
        if Double(calc_text.text!) == nil || calc_text.text! == "inf" || calc_text.text! == "nan" {
            clear()
        } else {
            calc_text.text! = String(calc_text.text!.dropLast())
        }
    }
    @IBAction func minClick(_ sender: Any) {
        if (calc_text.text!.hasPrefix("-")) {
            calc_text.text! = String(calc_text.text!.dropFirst())
        } else {
            calc_text.text! = "-" + calc_text.text!
        }
    }
    @IBAction func calcClick(_ sender: Any) {
        if Double(calc_text.text!) == nil {
            return
        }
        
        number2 = Double(calc_text.text!)!
        
        if (number2 == 0 && lastOp == "/") {
            calc_text.text! = "dzielenie przez 0!"
            error = true
            return
        }
        
        switch(lastOp) {
            
        case "+": 
            number1 += number2
            break
            
        case "-": 
            number1 -= number2
            break
    
        case "*": 
            number1 *= number2
            break
            
        case "/": 
            number1 /= number2
            break
            
        case "^": 
            number1 = pow(number1, number2)
            break
            
        case "%":
            number1 = number1 * 0.01 * number2
            break
        
        default:
            number1 = number2
            
        }
        
        calc_text.text! = String(number1)
    }
}
